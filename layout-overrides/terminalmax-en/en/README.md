# terminalmax-en: English layout for text and the terminal

Copy this folder to `~/.config/maliit/layouts/en/`. It needs a keyboard build
with the core terminal keys. Older builds cannot load it.

## Files

| File | What it is |
|---|---|
| `EnPad.qml` | The keys of the three pages: ABC, ?123, Fn |
| `Keyboard_en.qml` | `EnPad { variant: "text" }`, supports terminal mode |
| `Keyboard_en_url.qml`, `_url_search.qml` | `variant: "url"`: `/` left of space, `.com` right of it |
| `Keyboard_en_email.qml` | `variant: "email"`: `@` and `.com` |
| `test-harness/` | Checks the layout without the keyboard, see below |

The core keyboard supplies the rest: `CtrlAltKey` (Ctrl/Alt), `FunctionKey`,
`SequenceKey`, `InsertKey`, `TerminalModeKey` and the terminal strip.

## Layout

```
ABC                                  ?123 (one page)                 Fn
q w e r t y u i o p                  1 2 3 4 5 6 7 8 9 0              F1 … F10
 a s d f g h j k l [ ↵ ]              - = [ ] \ ; ' / ` [ ↵ ]          F11 F12 Home End PgUp PgDn Ins Del Paste [ ↵ ]
⇧ Ctrl z x c v b n m ↑ ⌫             ! @ # $ % & * ( ) ↑ ⌫            ?123 Ctrl Alt Esc Tab ⇧Tab ^C ^D ^Z ↑ ⌫
?123 🌐 , [ space ] . ← ↓ →          ABC 🌐 , [ space ] . ← ↓ →        ABC 🌐 , [ space ] . ← ↓ →
```

- Flick up on a key types its corner symbol (no long-press wait): `,` → `'`, `.` → `?`, `q` → `1`.
- Bottom-left key: tap goes to ?123 or ABC. Flick up goes to Fn (from Fn: to ?123).
- A space on ?123 goes back to ABC.
- Paste: tap pastes. Flick up opens the clipboard history (Klipper, over D-Bus).

## Terminal mode

- On (default for text fields): the strip `Esc Tab Alt | / - ~ " $ * = > >_` replaces
  the word ribbon, at half the key height. Suggestions, autocorrect, auto capitals,
  double-space full stop and preedit are off. Flick up or long-press a strip symbol for
  its second symbol.
- Off: tap `>_` at the right end of the strip. The strip then shows only the dimmed `>_`
  next to the word ribbon. Tap it again to turn the mode on.
- The choice stays when you switch languages. It resets when the keyboard restarts.
- URL and e-mail fields do not use terminal mode.

## Ctrl and Alt

Tap = for the next key only (`Ctrl•`). Double tap = locked (`Ctrl••`) until the next tap.
While Ctrl is on, the letters show what Ctrl+letter does.

| | Terminal mode | Other apps |
|---|---|---|
| Ctrl + letter | control character | `Ctrl+X` key event |
| Ctrl + `[ \ ] ^ _ ? space` | ESC, FS, GS, RS, US, DEL, NUL | `Ctrl+…` key event |
| Alt + key | ESC + key (Alt+. last argument) | `Alt+X` key event |
| Ctrl/Alt + ← → | ESC b / ESC f (word left / right) | `Ctrl+Left` … key event |
| Shift + arrow | plain arrow | select text (`Shift+Left` …) |

In other apps, the key events need the setting "Send shortcuts as real key events"
(`real-key-events`, off by default) and a maliit-framework with
`packaging/neon/grab-keyboard-for-real-key-events.patch`. The Qt 6 package has the
patch. For the Qt 5 keyboard, build the system framework with `build4neon-framework.sh`.
While the keyboard is shown, the physical keyboard then passes through it. When the
keyboard hides, the physical keyboard goes straight to the app again.

## Device tests

| # | Where | Do | Expected |
|---|---|---|---|
| 1 | Konsole | `ls -la \| grep x` with the strip for `-` and `\|` | runs, no page switches |
| 2 | Konsole | Ctrl, c · Alt, . · flick `\| &` | `^C` · last argument · `&` |
| 3 | Konsole | flick bottom-left → Fn → F10 in htop | htop quits |
| 4 | Konsole | ?123, `&`, space | `& ` typed, back on ABC |
| 5 | Kate | real-key-events on. Tap `>_` (turns it off), then Ctrl c / Ctrl v / Ctrl z | copy / paste / undo |
| 6 | Kate | real-key-events on. Fn → F5 with terminal mode off | real F5 key event |
| 7 | Kate | flick `,` | `'` typed at once |
| 8 | Kate | real-key-events on. Ctrl, ← · double-tap ⇧, ← ←, tap ⇧ | word jump · two characters selected |
| 9 | Konsole | type `i dont` | no suggestions, no underline, no `I don't` |
| 10 | any | Fn → flick Paste | the Klipper history menu opens |
| 11 | Kate | tap `>_` · tap the dimmed `>_` | mode off, suggestions next to `>_` · mode on |

## Test harness

`test-harness/` loads these layout files with stand-in keys from `stubs/` and taps
scripted sequences. It checks the layout only; the core rules for Ctrl/Alt have their own
test in the keyboard source (`tests/qmltests/tst_modifiers.qml`).

```bash
cd test-harness
QT_QPA_PLATFORM=offscreen qmltestrunner -import stubs -input tst_layout.qml
```

`run.py` prints the taps and saves `shot_*.png` screenshots of each page. It needs PySide6
with the Gui, Qml and Quick modules (`pip install PySide6-Essentials`):

```bash
python3 run.py en   # or en_url, en_email
```

When a core key API changes, update `stubs/keys/*.qml` to match.
