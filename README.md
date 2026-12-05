Maliit Keyboard Community Fork
==============================

This repository is still **Maliit Keyboard**: the original virtual keyboard for
Linux systems with Wayland and X11, implemented as a plug-in for the Maliit
Framework.

The purpose of this fork is not to replace Maliit with a different project
identity, but to keep `maliit/keyboard` usable by collecting compatible fixes
and improvements that were previously scattered across multiple community forks.

Maliit Keyboard evolved from the
[reference keyboard plug-in](https://github.com/maliit/plugins),
[Ubuntu Keyboard](https://launchpad.net/ubuntu-keyboard) and
[Lomiri Keyboard](https://github.com/maliit/keyboard/pull/60). Ubuntu Keyboard
was a fork of the reference plugin which was taking into account the special
UI/UX needs of Ubuntu Phone.

Why This Fork Exists
--------------------

The upstream project has useful fixes spread across several abandoned or
special-purpose forks, but no single fork contains all of them. This fork
aggregates the parts that are practical to keep together in one tree.

Changes Relative to Original `maliit/keyboard`
----------------------------------------------

Version 2.4.0 is the first release of this fork. It continues from upstream
2.3.1. The `master` branch builds the Qt 5 keyboard. The `dev-qt6-plasma`
branch has the same features and adds the Qt 6 build for KDE neon.

Compared with upstream `maliit/keyboard`, this fork adds:

### Gestures and keys

- a quick cursor swipe on the space key: move the finger at once (no hold),
  and the cursor follows it in all four directions. Shift + swipe selects
  text. Press and hold still opens the full cursor mode
- swipe deletion on the backspace key: swipe to the left to select text left
  of the cursor, and back to the right to make the selection smaller. The
  release deletes the selection; with no selection, it deletes nothing. Not
  in terminal mode
- flick up on a key types its corner symbol at once, without the long-press
  wait
- English layout navigation arrows, with long-press `Home`, `End`, `PgUp` and
  `PgDn` and hint labels on the arrow keys
- one-shot `Ctrl` and `Alt` keys for layouts (a double tap locks them).
  While `Ctrl` is on, the letter keys show what `Ctrl` + letter does. The
  `terminalmax-en` override uses them; the built-in layouts do not
- Shift + arrow selects text; the auto-capitals Shift does not

### Terminal mode

- a terminal mode for layouts that support it: the terminal strip
  (`Esc Tab Alt | / - ~ " $ * = >`) replaces the word ribbon, and
  suggestions, autocorrect, auto capitals, double-space full stop and preedit
  are off. In terminal mode, `Ctrl` and `Alt` send control characters and
  ESC prefixes
- the `>_` key at the right end of the strip turns the mode off and on. When
  the mode is off, the dimmed `>_` stays next to the word ribbon
- the built-in layouts do not support terminal mode. Use the `terminalmax-en`
  layout override, see [layout-overrides/README.md](layout-overrides/README.md)

### KDE Plasma integration

- live KDE Plasma color-scheme support: the keyboard follows the Colors
  setting and updates without a restart
- the desktop icon theme, and better key popup contrast
- a `paste` key action for layouts; a flick up opens the Plasma clipboard
  history (Klipper). The `terminalmax-en` override has a `Paste` key
- an optional setting to send shortcuts as real key events, so that `Ctrl+C`,
  `F5` and other shortcuts work in all applications. It needs a patched
  maliit-framework, see
  [terminalmax-en/en/README.md](layout-overrides/terminalmax-en/en/README.md)
- a Plasma 6 system settings URL fix
- key hover highlighting

### Layouts

- per-user layout overrides from `~/.config/maliit/layouts`
- the missing `de-ch` keyboard layout variant
- presets in `layout-overrides/`: `terminalmax-en` and `ukr-cyrextended`

### Fixes

- crash fixes for keyboard hide/show re-entrancy
- a fix for the regression where the keyboard does not reappear after hiding
- reduced VRAM usage while the keyboard is hidden, with follow-up stability
  fixes
- more robust surrounding-text handling, with tests for overflow protection
- the double-space full stop replaces the space in one step, so that no
  space stays before the full stop. On Wayland, this needs the maliit-framework
  patches in `packaging/neon/` on the `dev-qt6-plasma` branch, as the real key
  events setting does
- a fallback so the emoji keyboard still works when QML `LocalStorage` fails
- a fix for a typo that caused missing backspace and enter icons
- installed translation catalogs load correctly
- smaller fixes: a null check in the `visibleRectChanged` path, a build fix
  for its lambda capture, and an `UpdateNotifier` refactor
- debug logging is quiet by default, see [Debug Logging](#debug-logging)

Community Sources Incorporated
------------------------------

The current fork includes work adapted from these community repositories:

- `cwt/maliit-keyboard-robust`
  - crash, stability, VRAM, surrounding-text, emoji, and icon fixes
- `DanielMcInnes/keyboard`
  - hover feedback for keys
- `vojtapl/keyboard`
  - Plasma 6 settings integration fix
- `mbgevers/keyboard`
  - missing `de-ch` layout files
- `snetsplit/keyboard`
  - navigation-arrow idea, selectively adapted for the English layout

This fork intentionally does not import every change from those repositories.
Only the parts that fit this tree and are useful here are kept.

User Layout Overrides
---------------------

This fork also looks for per-user layout overrides in:

- `~/.config/maliit/layouts`

That directory is checked before the built-in system layout directory, so a user
layout can override an existing layout without rebuilding or reinstalling the
package.

Expected directory structure:

```text
~/.config/maliit/layouts/
└── en/
    ├── Keyboard_en.qml
    ├── Keyboard_en_email.qml
    ├── Keyboard_en_url.qml
    └── Keyboard_en_url_search.qml
```

Only the layout files belong there. Maliit ignores compiled language plugins
in the user override directory and loads the matching plugin from the keyboard
installation. You can remove any old `lib*plugin.so` files from the override.

Important: layout overrides are currently resolved per language directory, not
per individual file. If `~/.config/maliit/layouts/en` exists, Maliit will use
that directory as the active English layout directory. Content-specific layouts
such as email and URL fields are then loaded from the same directory:

```text
~/.config/maliit/layouts/en/Keyboard_en.qml
~/.config/maliit/layouts/en/Keyboard_en_email.qml
~/.config/maliit/layouts/en/Keyboard_en_url_search.qml
```

There is no fallback to the packaged English email or URL layout when one of
those files is missing from the override directory. In that case the keyboard
may show a blank white area for that content type. Phone and number fields are
different: they use the shared built-in `Keyboard_telephone.qml` and
`Keyboard_numbers.qml`, so they can continue to work even when the English
override directory is incomplete.

Example: override the normal English layout from the source tree:

```console
$ mkdir -p ~/.config/maliit/layouts/en
$ cp plugins/en/qml/Keyboard_en*.qml ~/.config/maliit/layouts/en/
```

Then edit only the copied files you want to customize.

If you are working from an installed package instead of this source tree, copy
the original files from your installed Maliit layouts directory, typically:

```text
<libdir>/maliit/keyboard2/languages/<lang>/
```

After adding or changing override files, restart the keyboard or switch away
from the language and back again so the layout path is re-evaluated.

User Device Profiles (Keyboard Height)
--------------------------------------

A device profile sets the keyboard height, the margins and the font sizes. The
`device` setting selects the profile: `default` or `tablet`. The keyboard looks
for `<profile>.json` in `~/.local/share/maliit/keyboard2/devices/` first, then in
the installed profiles:

```text
/usr/share/maliit/keyboard2/devices/                    (Qt 5 package)
/opt/maliit-keyboard-qt6/share/maliit/keyboard2/devices/ (Qt 6 package)
```

The keyboard height is a fraction of the screen height:

- `keyboardHeightPortrait`: `0.30` in `default`, `0.31` in `tablet`
- `keyboardHeightLandscape`: `0.39` in `default`, `0.34` in `tablet`

The key height is the keyboard height divided by the number of rows, so all
keys and the terminal strip become lower together. The fonts do not change.

Example: make the `tablet` keyboard 80 % of its height:

```console
$ mkdir -p ~/.local/share/maliit/keyboard2/devices
$ sed -e 's/"keyboardHeightPortrait": 0.31/"keyboardHeightPortrait": 0.25/' \
      -e 's/"keyboardHeightLandscape": 0.34/"keyboardHeightLandscape": 0.27/' \
      /usr/share/maliit/keyboard2/devices/tablet.json \
      > ~/.local/share/maliit/keyboard2/devices/tablet.json
$ gsettings get org.maliit.keyboard.maliit device
'tablet'
```

Copy the complete profile file. A value that is not in the user file does not
come from the installed profile; the keyboard uses its built-in default.

Restart the keyboard to apply the change. To go back to the installed profile,
remove the user file and restart the keyboard:

```console
$ rm ~/.local/share/maliit/keyboard2/devices/tablet.json
```

Debug Logging
-------------

Runtime debug logging follows the standard Qt/KDE logging-category mechanism.
Warnings and errors remain visible by default, while Maliit Keyboard debug
categories are quiet unless explicitly enabled.

The standalone `maliit-keyboard` executable also disables the noisy
`maliit.connection.wayland.debug` framework category by default.
`QT_LOGGING_RULES` and the user `qtlogging.ini` file can enable it again.

To enable all Maliit Keyboard debug logs for one run:

```console
$ QT_LOGGING_RULES='maliit.keyboard.*.debug=true;maliit.pinyin.debug=true;maliit.connection.wayland.debug=true' maliit-keyboard
```

To enable one category:

```console
$ QT_LOGGING_RULES='maliit.keyboard.inputmethod.debug=true' maliit-keyboard
```

Installed packages also provide a `maliit-keyboard.categories` file for KDE
debug tooling such as `kdebugsettings`.

Ubuntu Build Script
-------------------

For Ubuntu-based systems such as Ubuntu, Kubuntu, and KDE neon, you do not
need to clone the whole repository just to build a package.

Download the standalone `build4ubuntu.sh` script from this repository, make it
executable, and run it. The script downloads the current Debian source package,
pulls the selected fork branch, builds a `.deb`, and places the resulting
artifacts in its output directory.

Typical usage:

```console
$ chmod +x build4ubuntu.sh
$ ./build4ubuntu.sh --install-build-deps
$ sudo apt install ./path/to/output/*.deb
```

To build from a local clone without a push, set `FORK_URL` to the clone and
`FORK_REF` to the branch. The script builds only committed changes:

```console
$ FORK_URL=~/src/maliit-keyboard FORK_REF=master ./build4ubuntu.sh
```

Qt 6 Trial on KDE neon
----------------------

The Qt 6 build uses Plasma's native Qt platform theme and honours its icon and
colour scheme settings. It needs a Qt 6 build of the Maliit framework: the
stock Qt 5 framework cannot be linked into the Qt 6 keyboard. The default
CMake build and `build4ubuntu.sh` still use Qt 5.

On KDE neon, build the test package from this checkout:

```console
$ sudo apt install build-essential cmake ninja-build curl dpkg-dev gettext pkg-config \
    libglib2.0-dev libglib2.0-bin libdbus-1-dev libudev-dev libwayland-dev wayland-protocols \
    libxkbcommon-dev libhunspell-dev qt6-base-dev qt6-base-private-dev \
    qt6-declarative-dev qt6-multimedia-dev qt6-5compat-dev qt6-wayland-dev
$ bash build4neon-qt6.sh ~/build/maliit-neon-qt6
```

Install `libanthy-unicode-dev`, `libchewing3-dev`, and `libpinyin15-dev`
before building if you need Japanese or Chinese input methods.

The script builds the [Debian Qt 6 Maliit framework port](https://packages.debian.org/sid/libmaliit6-plugins2)
against Neon's installed Qt. Use the same build directory to reuse the
compiled files. Install the printed `maliit-keyboard-qt6_*.deb` with
`sudo apt install /path/to/package.deb`, then select **Maliit (Qt 6 Test)**
in **System Settings > Keyboard > Virtual Keyboard** in a Wayland session.
Switch back to **Maliit** to restore the Qt 5 keyboard; the package does not
replace it. Both builds share the same user settings and layout overrides.

This package targets KDE neon only. Its Wayland shell plugin uses private Qt
APIs, so rebuild it after a Qt update instead of upgrading or downgrading Qt
just for Maliit. Haptic feedback still requires the legacy Qt 5 backend; key
sounds are available in both builds.

After each rebuild, test showing and hiding the keyboard, mixed Unicode input,
email/URL/password fields, terminal Ctrl and Paste, the space and backspace
swipes, layout overrides, live light/dark changes, and touchscreen use after
suspend.

License
-------

The license of the combined work is LGPL-3.0-only.

The majority of individual files in `src` are under a BSD license as written in
`COPYING.BSD`.

The majority of individual files in `qml` are under LGPL-3.0-only. New
contributions in that directory should be licensed under LGPL-3.0-or-later or
aforementioned BSD license.

All new code outside the `qml` directory should be licensed as defined in
`COPYING.BSD`.
