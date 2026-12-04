import QtQuick 2.4
import QtTest 1.0

import "../../qml/keys/modifiers.js" as Modifiers

TestCase {
    name: "Modifiers"

    function mods(ctrl, alt, shift, terminal) {
        return { ctrl: ctrl, alt: alt, shift: shift, terminal: terminal };
    }

    function test_noModifierKeepsKey() {
        compare(Modifiers.apply("a", "", mods(false, false, false, true)), null);
        compare(Modifiers.apply("a", "", mods(false, false, false, false)), null);
        compare(Modifiers.apply("", "left", mods(false, false, false, false)), null);
    }

    function test_otherActionsKeepKey() {
        compare(Modifiers.apply("", "backspace", mods(true, false, false, true)), null);
        compare(Modifiers.apply("", "return", mods(true, true, false, false)), null);
    }

    function test_terminalCtrl() {
        compare(Modifiers.apply("c", "", mods(true, false, false, true)), { text: "\u0003", action: "" });
        compare(Modifiers.apply("C", "", mods(true, false, false, true)), { text: "\u0003", action: "" });
        compare(Modifiers.apply("[", "", mods(true, false, false, true)), { text: "\u001b", action: "" });
        compare(Modifiers.apply("", "space", mods(true, false, false, true)), { text: "\u0000", action: "" });
        compare(Modifiers.apply("1", "", mods(true, false, false, true)), { text: "1", action: "" });
    }

    function test_terminalAlt() {
        compare(Modifiers.apply(".", "", mods(false, true, false, true)), { text: "\u001b.", action: "" });
        compare(Modifiers.apply("x", "", mods(true, true, false, true)), { text: "\u001b\u0018", action: "" });
    }

    function test_terminalArrows() {
        compare(Modifiers.apply("", "left", mods(true, false, false, true)), { text: "\u001bb", action: "" });
        compare(Modifiers.apply("", "right", mods(false, true, false, true)), { text: "\u001bf", action: "" });
        compare(Modifiers.apply("", "up", mods(true, false, false, true)), { text: "", action: "up" });
        compare(Modifiers.apply("", "left", mods(false, false, true, true)), null);
    }

    function test_proseKeys() {
        compare(Modifiers.apply("c", "", mods(true, false, false, false)), { text: "Ctrl+C", action: "keysequence" });
        // "Z" from the auto-capitals Shift: no Shift in the shortcut
        compare(Modifiers.apply("C", "", mods(true, false, false, false)), { text: "Ctrl+C", action: "keysequence" });
        compare(Modifiers.apply("Z", "", mods(true, false, true, false)), { text: "Ctrl+Shift+Z", action: "keysequence" });
        compare(Modifiers.apply("", "space", mods(false, true, false, false)), { text: "Alt+Space", action: "keysequence" });
    }

    function test_proseArrows() {
        compare(Modifiers.apply("", "left", mods(true, false, false, false)), { text: "Ctrl+Left", action: "keysequence" });
        compare(Modifiers.apply("", "right", mods(false, false, true, false)), { text: "Shift+Right", action: "keysequence" });
        compare(Modifiers.apply("", "down", mods(true, false, true, false)), { text: "Ctrl+Shift+Down", action: "keysequence" });
    }

    function test_controlChar() {
        compare(Modifiers.controlChar("a"), "\u0001");
        compare(Modifiers.controlChar("?"), "\u007f");
        compare(Modifiers.controlChar("1"), "");
    }

    function test_ctrlHint() {
        compare(Modifiers.ctrlHint("c", true), "int");
        compare(Modifiers.ctrlHint("C", false), "copy");
        compare(Modifiers.ctrlHint("q", false), "");
    }
}
