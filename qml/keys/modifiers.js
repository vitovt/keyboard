/*
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU Lesser General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

.pragma library

var controlChars = {
    " ": "\u0000", "@": "\u0000", "2": "\u0000",
    "[": "\u001b", "3": "\u001b",
    "\\": "\u001c", "4": "\u001c",
    "]": "\u001d", "5": "\u001d",
    "^": "\u001e", "6": "\u001e",
    "_": "\u001f", "/": "\u001f", "7": "\u001f",
    "?": "\u007f", "8": "\u007f"
};

function isArrow(action) {
    return action === "left" || action === "right" || action === "up" || action === "down";
}

// Ctrl+key as a terminal control character, or "" if there is none
function controlChar(key) {
    var c = key.toLowerCase();
    var code = c.charCodeAt(0);
    if (c.length === 1 && code >= 97 && code <= 122)
        return String.fromCharCode(code - 96);
    return controlChars.hasOwnProperty(c) ? controlChars[c] : "";
}

function prefix(mods) {
    return (mods.ctrl ? "Ctrl+" : "") + (mods.alt ? "Alt+" : "") + (mods.shift ? "Shift+" : "");
}

/*
 * Applies latched modifiers to a key. mods: { ctrl, alt, shift, terminal }; shift is a Shift that the user pressed.
 * Returns { text, action } for event_handler.onKeyReleased(), or null to send the key unchanged.
 * Terminal: Ctrl gives control characters, Alt an ESC prefix (Alt+b / Alt+f jump words).
 * Other apps: real key events through the "keysequence" action.
 */
function apply(text, action, mods) {
    if (isArrow(action)) {
        if (mods.terminal) {
            if (!mods.ctrl && !mods.alt)
                return null;
            if (action === "left" || action === "right")
                return { text: "\u001b" + (action === "left" ? "b" : "f"), action: "" };
            return { text: "", action: action };
        }
        if (!mods.ctrl && !mods.alt && !mods.shift)
            return null;
        return { text: prefix(mods) + action.charAt(0).toUpperCase() + action.slice(1), action: "keysequence" };
    }

    if ((!mods.ctrl && !mods.alt) || (action !== "" && action !== "space"))
        return null;

    var key = action === "space" ? " " : text;
    if (key === "")
        return null;

    if (mods.terminal) {
        var out = key;
        if (mods.ctrl) {
            var cc = controlChar(key);
            if (cc !== "")
                out = cc;
        }
        return { text: mods.alt ? "\u001b" + out : out, action: "" };
    }

    // Only a Shift that the user pressed counts: the auto-capitals Shift must not turn Ctrl+C into Ctrl+Shift+C
    var shifted = mods.shift && key !== key.toLowerCase();
    var name = key === " " ? "Space" : key.toUpperCase();
    return { text: prefix({ ctrl: mods.ctrl, alt: mods.alt, shift: shifted }) + name, action: "keysequence" };
}

var terminalCtrlHints = { a: "home", c: "int", d: "EOF", e: "end", l: "clear", r: "find",
                          u: "del line", w: "del word", z: "suspend" };
var proseCtrlHints = { a: "all", c: "copy", f: "find", s: "save", v: "paste", x: "cut", y: "redo", z: "undo" };

// Short description of Ctrl+key, or "" if there is none
function ctrlHint(key, terminal) {
    var hints = terminal ? terminalCtrlHints : proseCtrlHints;
    var c = key.toLowerCase();
    return hints.hasOwnProperty(c) ? hints[c] : "";
}
