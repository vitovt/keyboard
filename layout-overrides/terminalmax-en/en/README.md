# English override layouts, Proposal A (drop-in edition)

For `~/.config/maliit/layouts/en/`. These files use only the keys and calls your current
override files already use: `CharKey`, `ActionKey`, `ShiftKey`, `BackspaceKey`, `ReturnKey`,
`SpaceKey`, `LanguageKey`, `ArrowKey`, `UrlKey`, `KeyPad`, `preeditHandler`,
`event_handler.onKeyReleased`, and your `TerminalInsertKey` / `TerminalSequenceKey`.

## Install (10 min)

```bash
cd ~/.config/maliit/layouts
cp -a en en.backup-$(date +%F)
cp EnPad.qml ModCharKey.qml Keyboard_en.qml Keyboard_en_url.qml Keyboard_en_url_search.qml Keyboard_en_email.qml en/
# keep: TerminalInsertKey.qml, TerminalSequenceKey.qml, libenplugin.so, overrides.csv
# TerminalCtrlCharKey.qml is no longer used (ModCharKey replaces it); leaving it is harmless
```

Then restart maliit-keyboard. Rollback: copy the backup folder back.

## Files

| File | What it is |
|---|---|
| `EnPad.qml` | All keys and logic: ABC, one-page ?123, Fn, terminal strip, Ctrl/Alt |
| `ModCharKey.qml` | Your TerminalCtrlCharKey idea, generalised: routes a key to the pad while Ctrl or Alt is on |
| `Keyboard_en.qml` | `EnPad { variant: "text" }`, starts in terminal mode |
| `Keyboard_en_url.qml`, `_url_search.qml` | `variant: "url"`: `/` left of space, `.com` right of it, starts in prose mode |
| `Keyboard_en_email.qml` | `variant: "email"`: `@` and `.com` |

## Test these 6 things first (5 min)

| # | Where | Do | Expected |
|---|---|---|---|
| 1 | Konsole | `ls -la \| grep x` using the strip for `-` and `\|` | command runs, 0 layer switches |
| 2 | Konsole | Ctrl, c · Alt, . · long-press `\|` | `^C` · last argument inserted · `&` |
| 3 | Konsole | ?123, Fn, F10 in htop | htop quits (same escape sequence as your old Fn) |
| 4 | Konsole | ?123, `&`, space | `& ` typed and you're back on ABC |
| 5 | Kate | Fn → `>_ on` (turns it off), then Ctrl c / Ctrl v / Ctrl z | copy / paste / undo work |
| 6 | Kate | Fn → F5 with terminal mode off | real F5 key event |

Test 5 and 6 are the only new mechanism: in prose mode, Ctrl/Alt and F-keys send
`"Ctrl+C"`, `"F5"`… with action `"keysequence"`, the same call your `TerminalSequenceKey`
already uses for Esc/Home/End. If your rewrite drops modifiers on keysequence, they will do
nothing, and the fix belongs in the core.

## How Ctrl and Alt work

| | Terminal mode | Prose mode |
|---|---|---|
| Ctrl + letter | control character (your current method) | `Ctrl+X` key event |
| Ctrl + `[ \ ] ^ _ ? space` | ESC, FS, GS, RS, US, DEL, NUL | `Ctrl+…` key event |
| Alt + key | ESC + key: Alt+. last arg, Alt+b / Alt+f word left/right | `Alt+X` key event |
| Ctrl/Alt + arrows | no effect (`ArrowKey` doesn't route through a handler) | no effect |

Tap Ctrl/Alt = applies to the next key only; tap again = cancel. The label shows `Ctrl•` while armed.

## Terminal mode

- On: the strip row `>_ Esc Tab Alt | / - ~ " $ * = >` appears as a full-height 5th row,
  so all keys are 20% shorter. Second symbol on each = long-press.
- Off: tap `>_` in the strip. On again: Fn → `>_ off`.
- It resets to the default (on for text fields, off for URL/e-mail) whenever the layout reloads,
  e.g. after a language switch. Persisting it needs `Qt.labs.settings`; I left that out on purpose,
  because a missing QML module would stop the whole layout from loading.

## Things only your core can fix

1. **Flick up = corner hint** (no 300 ms long-press). Biggest prose win in the simulation.
2. **Terminal strip in the word-ribbon slot** instead of a 5th row, plus autocorrect,
   auto-capitals and preedit off while it is shown. Your `overrides.csv` turns `i` into `I` and
   `im` into `I'm`, and the screenshot showed a bold autocorrect candidate while typing in a terminal.
3. **Modifiers on `ArrowKey`**: Ctrl+← word jumps and Shift+← selection in GUI apps.
   Without it, "select a word and copy it" can't be done from the keys.

## Notes on your current files

- `Keyboard_en.qml`: Ctrl sends control characters. Good in Konsole, but Ctrl+C/V/Z do nothing in
  GUI apps, and Ctrl never reaches the arrows. Ctrl on a non-letter quietly cancels the latch.
- Fn's exit (ABC, bottom-right) and entry (Fn, bottom-middle) are in different places; ↑ sits
  roughly one key to the right of ↓ because the bottom row is anchored from the right edge.
- `Keyboard_en_url.qml` has no space key at all, and none of the URL/e-mail layouts have Ctrl,
  arrows or Fn, so the keyboard changes completely when you focus an address bar.
- `?123` is the stock two-page file: `" _ | & >` and backtick are on page 2.
- Don't name a QML property `layer`: it is a FINAL property of `Item`, and the layout fails to load.
  The test harness caught this in my first draft (the pad uses `page`).

## Test harness

`test-harness/` loads these layouts in plain Qt Quick with stand-in Maliit keys, taps keys and
prints what would reach `event_handler`, so you can check a layout before restarting the keyboard:

```bash
pip install PySide6-Essentials
cp -r test-harness ~/.config/maliit/layouts/en/     # it loads the layouts from its parent folder
cd ~/.config/maliit/layouts/en/test-harness && python3 run.py en   # or en_url, en_email
```

It also saves `shot_*.png` screenshots of each layer next to `run.py`.

The stand-in keys only mimic what your files use; the real check is still the 6 tests above.
