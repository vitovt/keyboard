/* 
 * Copyright (c) 2017 Jan Arne Petersen
 *
 * Permission is hereby granted, free of charge, to any person obtaining
 * a copy of this software and associated documentation files (the
 * "Software"), to deal in the Software without restriction, including
 * without limitation the rights to use, copy, modify, merge, publish,
 * distribute, sublicense, and/or sell copies of the Software, and to
 * permit persons to whom the Software is furnished to do so, subject to
 * the following conditions:
 *
 * The above copyright notice and this permission notice (including the
 * next paragraph) shall be included in all copies or substantial
 * portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
 * MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
 * NONINFRINGEMENT.  IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
 * BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
 * ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
 * CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

#include <QGuiApplication>
#include <QLoggingCategory>
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
#include <QDir>
#include <QFileSystemWatcher>
#include <QPalette>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#endif

#include <maliit/standaloneinputmethod.h>
#include <src/plugin/plugin.h>

namespace {

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
class PlasmaPalette : public QObject
{
public:
    explicit PlasmaPalette(QObject *parent)
        : QObject(parent)
        , path(QDir(QStandardPaths::writableLocation(QStandardPaths::ConfigLocation))
                   .filePath(QStringLiteral("kdeglobals")))
        , fallback(QGuiApplication::palette())
    {
        if (!QString::fromLocal8Bit(qgetenv("XDG_CURRENT_DESKTOP"))
                 .split(QLatin1Char(':')).contains(QStringLiteral("KDE"), Qt::CaseInsensitive)) {
            return;
        }

        timer.setSingleShot(true);
        timer.setInterval(100);
        const auto scheduleReload = [this] { timer.start(); };
        connect(&watcher, &QFileSystemWatcher::fileChanged, this, scheduleReload);
        connect(&watcher, &QFileSystemWatcher::directoryChanged, this, scheduleReload);
        connect(&timer, &QTimer::timeout, this, [this] { reload(); });
        watcher.addPath(QFileInfo(path).absolutePath());
        reload();
    }

private:
    void reload()
    {
        // Plasma can replace kdeglobals atomically, removing the file watch.
        if (QFileInfo::exists(path) && !watcher.files().contains(path)) {
            watcher.addPath(path);
        }

        QSettings settings(path, QSettings::IniFormat);
        settings.sync();
        if (settings.status() != QSettings::NoError) {
            return;
        }

        QPalette palette = fallback;
        const auto setColor = [&](QPalette::ColorRole role, const char *key) {
            const auto rgb = settings.value(QString::fromLatin1(key)).toStringList();
            if (rgb.size() != 3) {
                return;
            }
            int channels[3];
            for (int i = 0; i < 3; ++i) {
                bool ok = false;
                channels[i] = rgb.at(i).toInt(&ok);
                if (!ok || channels[i] < 0 || channels[i] > 255) {
                    return;
                }
            }
            palette.setColor(role, QColor(channels[0], channels[1], channels[2]));
        };
        setColor(QPalette::Window, "Colors:Window/BackgroundNormal");
        setColor(QPalette::WindowText, "Colors:Window/ForegroundNormal");
        setColor(QPalette::Base, "Colors:View/BackgroundNormal");
        setColor(QPalette::AlternateBase, "Colors:View/BackgroundAlternate");
        setColor(QPalette::Text, "Colors:View/ForegroundNormal");
        setColor(QPalette::Button, "Colors:Button/BackgroundNormal");
        setColor(QPalette::ButtonText, "Colors:Button/ForegroundNormal");
        setColor(QPalette::Highlight, "Colors:Selection/BackgroundNormal");
        setColor(QPalette::HighlightedText, "Colors:Selection/ForegroundNormal");
        setColor(QPalette::ToolTipBase, "Colors:Tooltip/BackgroundNormal");
        setColor(QPalette::ToolTipText, "Colors:Tooltip/ForegroundNormal");
        if (palette != QGuiApplication::palette()) {
            QGuiApplication::setPalette(palette);
        }
    }

    const QString path;
    const QPalette fallback;
    QFileSystemWatcher watcher;
    QTimer timer;
};
#endif

// Qt 6 reads QT_LOGGING_RULES when the first logging category is created, which can
// be before main(), so setting the variable here has no effect. Filter rules work at
// any time, and QT_LOGGING_RULES and the user qtlogging.ini still override them.
void setDefaultLoggingRules()
{
    QLoggingCategory::setFilterRules(QStringLiteral("maliit.connection.wayland.debug=false"));
}

} // namespace

int main(int argc, char **argv) {
    setenv("QT_IM_MODULE", "none", true);
    setenv("QT_WAYLAND_SHELL_INTEGRATION", "inputpanel-shell", true);
    setDefaultLoggingRules();

    QGuiApplication app(argc, argv);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    PlasmaPalette plasmaPalette(&app);
#endif

    MaliitKeyboardPlugin plugin;
    Maliit::StandaloneInputMethod inputMethod(&plugin);

    return app.exec();
}
