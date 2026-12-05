// Run: qmltestrunner -import stubs -input tst_layout.qml   (from this folder; QT_QPA_PLATFORM=offscreen)
import QtQuick 2.4
import QtTest 1.0
import MaliitKeyboard 2.0
Item {
    id: panel
    width: 1536; height: 440
    property real keyWidth: 100
    property real keyHeight: 100
    property string activeKeypadState: "NORMAL"
    property bool autoCapsTriggered: false
    property bool terminalModeEnabled: true
    property bool ctrlLatched: false
    property bool altLatched: false
    property var log: []
    property var event_handler: QtObject {
        function onKeyReleased(t, a) { panel.log.push(t + "|" + a); }
    }
    Binding { target: Keyboard; property: "terminalMode"; value: panel.terminalModeEnabled && !!loader.item && loader.item.terminalModeSupported }
    function sendKey(text, action) {
        var mods = (ctrlLatched ? "Ctrl+" : "") + (altLatched ? "Alt+" : "");
        var arrow = ["left", "right", "up", "down"].indexOf(action) >= 0;
        if (mods !== "" && (arrow || action === "" || action === "space")) {
            event_handler.onKeyReleased(mods + text, action); ctrlLatched = false; altLatched = false; return;
        }
        event_handler.onKeyReleased(text, action);
    }
    Loader { id: loader; anchors.fill: parent }
    function allKeys(item, out) {
        out = out || [];
        for (var i = 0; i < item.children.length; ++i) {
            var c = item.children[i];
            if (c.objectName === "key" && isVisible(c)) out.push(c);
            allKeys(c, out);
        }
        return out;
    }
    function isVisible(c) { while (c) { if (!c.visible) return false; c = c.parent; } return true; }
    function tap(lbl, longIdx, flick) {
        var ks = allKeys(loader.item);
        for (var i = 0; i < ks.length; ++i) if (ks[i].label === lbl) { ks[i].tap(longIdx, flick); return; }
        throw new Error("no key " + lbl + " on " + loader.item.page);
    }
    function take() { var l = log; log = []; return l.join(" ; "); }

    TestCase {
        name: "EnPad"
        when: windowShown
        function init() { panel.terminalModeEnabled = true; panel.log = []; }
        function load(v) {
            loader.source = "";
            loader.source = Qt.resolvedUrl("../Keyboard_" + v + ".qml");
            verify(loader.status === Loader.Ready, "layout loads");
            compare(loader.item.page, "ABC");
        }
        function test_text() {
            load("en");
            verify(Keyboard.terminalMode);
            tap("l"); tap("s"); tap("space");
            compare(take(), "l| ; s| ;  |space");
            tap(",", -1, true); tap(".", -1, true);
            compare(take(), "'| ; ?|");
            tap("Ctrl"); tap("c"); tap("Ctrl"); tap("←");
            compare(take(), "Ctrl+c| ; Ctrl+\u2190|left");
            tap("?123"); compare(loader.item.page, "SYM");
            tap("!"); tap("&"); tap("space");
            compare(take(), "!| ; &| ;  |space");
            compare(loader.item.page, "ABC");
            tap("?123", -1, true); compare(loader.item.page, "FN");
            tap("F10"); tap("Home"); tap("^C"); tap("Tab"); tap("Esc");
            compare(take(), "<xterm F10>| ; Home|keysequence ; \u0003| ; \t| ; Esc|keysequence");
            var shown = Keyboard.clipboardHistoryShown;
            tap("Paste"); tap("Paste", -1, true);
            compare(take(), "|paste");
            compare(Keyboard.clipboardHistoryShown, shown + 1);
            tap("Alt"); tap("ABC"); compare(loader.item.page, "ABC"); tap(".");
            compare(take(), "Alt+.|");
        }
        function test_proseToggle() {
            load("en");
            tap("?123", -1, true);
            tap("⇧Tab");
            compare(take(), "Shift+Tab|keysequence");
            panel.terminalModeEnabled = false;
            verify(!Keyboard.terminalMode);
            tap("F5");
            compare(take(), "F5|keysequence");
            tap("ABC", -1, true); compare(loader.item.page, "SYM");
            tap("ABC", -1, true); compare(loader.item.page, "FN");
        }
        function test_url() {
            load("en_url");
            verify(!Keyboard.terminalMode, "url does not support terminal mode");
            tap("/"); compare(take(), "/|");
        }
        function test_email() {
            load("en_email");
            tap("@"); compare(take(), "@|");
        }
    }
}
