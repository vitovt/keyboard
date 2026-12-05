import sys, os
BASE = os.path.dirname(os.path.abspath(__file__))
LAYDIR = os.path.dirname(BASE)   # the folder with Keyboard_en*.qml and EnPad.qml
os.environ["QT_QPA_PLATFORM"] = "offscreen"
from PySide6.QtCore import QObject, Slot, QUrl, QTimer
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView

class EH(QObject):
    def __init__(self): super().__init__(); self.log = []
    @Slot(str, str)
    def onKeyReleased(self, text, action):
        self.log.append((text, action))

app = QGuiApplication(sys.argv)
variant = sys.argv[1] if len(sys.argv) > 1 else "en"
eh = EH()
v = QQuickView()
v.engine().addImportPath(os.path.join(BASE, "stubs"))
v.rootContext().setContextProperty("event_handler", eh)
v.rootContext().setContextProperty("layoutUrl", QUrl.fromLocalFile(os.path.join(LAYDIR, f"Keyboard_{variant}.qml")))
errs = []
v.engine().warnings.connect(lambda ws: errs.extend(w.toString() for w in ws))
v.setSource(QUrl.fromLocalFile(os.path.join(BASE, "harness.qml")))
for e in v.errors(): print("ERR", e.toString())
v.resize(1536, 440); v.show()
root = v.rootObject()
from PySide6.QtCore import QMetaObject, Q_ARG, Q_RETURN_ARG, Qt
def call(name, *args):
    from PySide6.QtQml import QJSValue
    return root.metaObject().invokeMethod(root, name, Q_RETURN_ARG("QVariant"), *[Q_ARG("QVariant", a) for a in args])
def grab(name):
    app.processEvents(); v.grabWindow().save(os.path.join(BASE, f"shot_{variant}_{name}.png"))
def tap(lbl, li=-1, flick=False):
    call("tap", lbl, li, flick); app.processEvents()
def layer(): return call("pg")
def flush(tag):
    print(f"  {tag:28} -> {[ (t.encode('unicode_escape').decode(), a) for t,a in eh.log]}  [{layer()}]"); eh.log.clear()

app.processEvents()
print("start", layer())
grab("abc")
if variant == "en":
    for ch in "ls": tap(ch)
    tap("space"); tap("?123"); tap("-"); tap("ABC"); tap("l"); tap("a"); flush("ls -la (?123 for -)")
    tap(",", flick=True); tap(".", flick=True); flush("flick , .  -> ' ?")
    tap(",", 0); tap(".", 2); flush("long-press , .")
    tap("Ctrl"); tap("c"); flush("Ctrl c (term)")
    tap("Ctrl"); tap("⇧"); tap("v"); flush("Ctrl Shift v (term)")
    tap("Ctrl"); tap("←"); flush("Ctrl ← (term)")
    tap("?123"); grab("sym"); tap("&"); tap("!"); tap("space"); flush("?123 & ! space -> ABC")
    tap("?123", flick=True); grab("fn"); tap("Alt"); tap("ABC"); tap("."); flush("Fn Alt, ABC . (term)")
    tap("?123", flick=True); tap("F10"); tap("Home"); tap("^C"); tap("Tab"); tap("Esc"); flush("Fn F10 Home ^C Tab Esc (term)")
    tap("Paste"); tap("Paste", flick=True); flush("Fn Paste, flick Paste")
    tap("⇧Tab"); flush("Fn ⇧Tab")
    # The core terminal strip turns the mode off; the harness has no strip
    root.setProperty("terminalModeEnabled", False)
    tap("F10"); flush("Fn F10 (prose)")
    tap("ABC"); grab("abc_prose"); tap("Ctrl"); tap("c"); tap("Ctrl"); tap("z"); flush("Ctrl c, Ctrl z (prose)")
    tap("q", 0); tap("e", 0); flush("long-press q e")
    print("GEOM", call("geometry")[:900])
print("WARNINGS", [e for e in errs][:10])
