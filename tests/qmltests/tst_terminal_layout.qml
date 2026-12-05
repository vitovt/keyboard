// Loads the terminalmax-en preset with the real core keys and stub MaliitKeyboard singletons
import QtQuick 2.4
import QtQuick.Controls 2.12
import QtTest 1.0
import MaliitKeyboard 2.0
import "../../qml" as Core

Item {
    id: fullScreenItem
    width: 1536; height: 700
    property bool landscape: true
    property bool cursorSwipe: false
    property int prevSwipePositionX
    property int prevSwipePositionY
    property var timerSwipe: Timer {}
    // The steps of Keyboard.qml for the quick swipe of the space key, which passes send
    function processSwipe(x, y, send) {
        if (!send) return;
        if (Math.abs(x - prevSwipePositionX) > Device.gu(1)) { send(x < prevSwipePositionX ? "left" : "right"); prevSwipePositionX = x; }
        if (Math.abs(y - prevSwipePositionY) > Device.gu(4)) { send(y < prevSwipePositionY ? "up" : "down"); prevSwipePositionY = y; }
    }
    property int reports: 0
    function reportKeyboardVisibleRect() { reports++; }
    property var log: []
    property var event_handler: QtObject {
        function onKeyPressed(t, a) {}
        function onKeyReleased(t, a) { fullScreenItem.log.push(t + "|" + a); }
        function onKeyExited(t, a) { fullScreenItem.log.push("exit|" + a); }
    }
    SystemPalette { id: systemPalette }
    Item {
        id: canvas
        property string layoutId
        property bool extendedKeysShown: false
        property var languageMenu: QtObject { function open() {} function close() {} }
    }
    MouseArea { id: swipeArea }
    Item { id: keyboardSurface }
    NumberAnimation { id: bounceBackAnimation }

    Core.KeyboardContainer { id: keypad; anchors.fill: parent; anchors.topMargin: 260 }

    function keys(item, out) {
        out = out || [];
        for (var i = 0; i < item.children.length; ++i) {
            var c = item.children[i];
            if (c.label !== undefined && c.currentlyPressed !== undefined && shown(c)) out.push(c);
            keys(c, out);
        }
        return out;
    }
    function shown(c) { while (c) { if (!c.visible) return false; c = c.parent; } return true; }
    function key(lbl) {
        var ks = keys(keypad);
        for (var i = 0; i < ks.length; ++i) if (ks[i].label === lbl) return ks[i];
        throw new Error("no key " + lbl);
    }
    function take() { var l = log; log = []; return l.join(" ; "); }
    function texts(item, out) {
        out = out || [];
        for (var i = 0; i < item.children.length; ++i) {
            var c = item.children[i];
            if (c.text !== undefined && c.visible && typeof c.text === "string" && c.text !== "") out.push(c.text);
            texts(c, out);
        }
        return out;
    }

    TestCase {
        name: "TerminalLayout"
        when: windowShown

        function tap(lbl) { var k = key(lbl); mouseClick(k, k.width / 2, k.height / 2); wait(20); }
        function flick(lbl) {
            var k = key(lbl); var x = k.width / 2, y = k.height * 0.8;
            mousePress(k, x, y); mouseMove(k, x, y - 12); mouseMove(k, x, y - 30); mouseRelease(k, x, y - 30); wait(20);
        }

        function test_1_loads() {
            var loader = findChild(keypad, "characterKeyPadLoader");
            verify(loader.item, "layout loaded");
            compare(loader.item.page, "ABC");
            verify(Keyboard.terminalMode, "terminal mode on for text");
            var strip = findChild(keypad, "terminalStrip");
            verify(strip.visible);
            compare(strip.height, Math.round(keypad.keyHeight * 0.5));
            compare(keypad.terminalStripHeight, strip.height);
            verify(strip.y < 0, "strip is above the keys");
            compare(key("Esc").mapToItem(strip, 0, 0).x, 0);
            var toggle = findChild(strip, "terminalModeToggle");
            compare(toggle.x + toggle.width, strip.width);
            compare(keypad.terminalToggleWidth, toggle.width);
            compare(keypad.keyHeight, keypad.height / 4);
        }
        function test_2_typing() {
            log = [];
            tap("l"); tap("s");
            compare(take(), "l| ; s|");
            flick(",");
            compare(take(), "'|");
            flick("q");
            compare(take(), "1|");
        }
        function test_3_ctrl() {
            tap("Ctrl");
            compare(key("Ctrl•").label, "Ctrl•");
            verify(texts(key("c")).indexOf("int") >= 0, "ctrl preview shown");
            tap("c");
            compare(take(), "\u0003|");
            compare(key("Ctrl").label, "Ctrl");
            verify(texts(key("c")).indexOf("int") < 0, "ctrl preview hidden");
            tap("Ctrl"); tap("←");
            compare(take(), "\u001bb|");
        }
        function test_4_ctrlLock() {
            wait(500);
            var k = key("Ctrl");
            mouseClick(k); mouseClick(k); wait(20);
            compare(k.label, "Ctrl••");
            tap("c"); tap("d");
            compare(take(), "\u0003| ; \u0004|");
            tap("Ctrl••");
            compare(k.label, "Ctrl");
            tap("c");
            compare(take(), "c|");
        }
        function test_5_strip() {
            tap("Esc"); tap("Tab"); tap("| &");
            compare(take(), "Esc|keysequence ; \t| ; ||");
            flick("| &");
            compare(take(), "&|");
            tap("Alt"); tap(".");
            compare(take(), "\u001b.|");
        }
        function test_6_pages() {
            tap("?123");
            var loader = findChild(keypad, "characterKeyPadLoader");
            compare(loader.item.page, "SYM");
            tap("&"); tap(" ");
            compare(take(), "&| ; |space");
            compare(loader.item.page, "ABC");
            flick("?123");
            compare(loader.item.page, "FN");
            tap("F10"); tap("Home");
            compare(take(), "\u001b[21~| ; Home|keysequence");
            var shown = Keyboard.clipboardHistoryShown;
            flick("Paste");
            compare(Keyboard.clipboardHistoryShown, shown + 1);
            compare(take(), "");
        }
        function test_7_prose() {
            var loader = findChild(keypad, "characterKeyPadLoader");
            if (loader.item.page !== "FN") flick(loader.item.page === "ABC" ? "?123" : "ABC");
            tap(">_ on");
            verify(!Keyboard.terminalMode);
            // Only the dimmed toggle stays, so that one tap turns the mode on again
            var strip = findChild(keypad, "terminalStrip");
            verify(strip.visible);
            compare(keypad.terminalStripHeight, strip.height);
            verify(keys(strip).length === 1, "only the toggle is shown");
            verify(key(">_").opacity < 1);
            tap(">_");
            verify(Keyboard.terminalMode);
            compare(key(">_").opacity, 1);
            verify(keys(strip).length > 1, "terminal keys are back");
            tap(">_");
            verify(!Keyboard.terminalMode);
            tap("F5");
            compare(take(), "F5|keysequence");
            tap("ABC");
            tap("Ctrl");
            verify(texts(key("c")).indexOf("copy") >= 0);
            tap("c");
            compare(take(), "Ctrl+C|keysequence");
            var shiftKey = null, ks = keys(keypad);
            for (var i = 0; i < ks.length; ++i) if (ks[i].action === "shift") shiftKey = ks[i];
            mouseClick(shiftKey); wait(20);
            compare(keypad.activeKeypadState, "SHIFTED");
            tap("←");
            compare(take(), "Shift+Left|keysequence");
            compare(keypad.activeKeypadState, "NORMAL");
            keypad.activeKeypadState = "SHIFTED"; keypad.autoCapsTriggered = true;
            tap("←");
            compare(take(), "←|left");
            // The auto-capitals Shift must not get into Ctrl shortcuts
            keypad.activeKeypadState = "SHIFTED"; keypad.autoCapsTriggered = true;
            tap("Ctrl");
            tap("c");
            compare(take(), "Ctrl+C|keysequence");
        }

        // Core key names must not clash with the keys/ folders of language plugins
        function test_8_pluginLayouts() {
            var loader = findChild(keypad, "characterKeyPadLoader");
            Keyboard.pluginRoot = Qt.resolvedUrl("../../plugins");
            var langs = ["en", "ja", "ko", "th"];
            for (var i = 0; i < langs.length; ++i) {
                Keyboard.activeLanguage = langs[i];
                verify(loader.item, langs[i] + " layout loads");
                verify(!Keyboard.terminalMode, langs[i] + " has no terminal mode");
            }
            Keyboard.activeLanguage = "en";
            Keyboard.pluginRoot = "";
            verify(loader.item && loader.item.terminalModeSupported);
        }

        // Terminal mode is off since test_7, so Shift + arrow selects
        function test_9_spaceSwipe() {
            var k = key(" "), x = k.width / 2, y = k.height / 2;
            tap(" ");
            compare(take(), "|space");

            // Less than Device.gu(2) across: still a space
            mousePress(k, x, y); mouseMove(k, x + 10, y); mouseRelease(k, x + 10, y); wait(20);
            compare(take(), "|space");

            // A quick swipe moves at once, also down and outside the key; a long hold does not start cursor mode
            mousePress(k, x, y);
            mouseMove(k, x + 20, y); mouseMove(k, x + 30, y); mouseMove(k, x + 40, y);
            mouseMove(k, x + 40, y + 40); mouseMove(k, x + 40, k.height + 50);
            wait(1200);
            verify(!fullScreenItem.cursorSwipe);
            mouseRelease(k, x + 40, k.height + 50); wait(20);
            compare(take(), "|right ; |right ; |down ; |down");

            // Shift + swipe selects, and the gesture uses up the one-shot Shift
            var shiftKey = null, ks = keys(keypad);
            for (var i = 0; i < ks.length; ++i) if (ks[i].action === "shift") shiftKey = ks[i];
            mouseClick(shiftKey); wait(20);
            compare(keypad.activeKeypadState, "SHIFTED");
            mousePress(k, x, y); mouseMove(k, x - 20, y); mouseMove(k, x - 30, y); mouseRelease(k, x - 30, y); wait(20);
            compare(take(), "Shift+Left|keysequence");
            compare(keypad.activeKeypadState, "NORMAL");

            // Hold without a move: the cursor mode as before
            mousePress(k, x, y); wait(1200);
            verify(fullScreenItem.cursorSwipe);
            mouseRelease(k, x, y); wait(20);
            compare(take(), "");
            fullScreenItem.cursorSwipe = false;
        }

        // Runs after test_9_spaceSwipe: terminal mode is off. Three characters are left of the cursor.
        function test_9b_backspaceSwipe() {
            var k = null, ks = keys(keypad);
            for (var i = 0; i < ks.length; ++i) if (ks[i].action === "backspace") k = ks[i];
            var x = k.width / 2, y = k.height / 2;
            var start = "exit|backspace ; |commit ; ";
            var prev = "SelectPreviousChar|keysequence", next = "SelectNextChar|keysequence";

            mouseClick(k, x, y); wait(20);
            compare(take(), "|backspace");

            // The first character at once, then one per Device.gu(1), at most three; back to the right makes it smaller
            mousePress(k, x, y);
            mouseMove(k, x - 10, y); mouseMove(k, x - 20, y); mouseMove(k, x - 30, y);
            mouseMove(k, x - 40, y); mouseMove(k, x - 50, y); mouseMove(k, x - 40, y);
            mouseRelease(k, x - 40, y); wait(20);
            compare(take(), start + [prev, prev, prev, next].join(" ; ") + " ; Backspace|keysequence");

            // With no selection left, the release deletes nothing
            mousePress(k, x, y);
            mouseMove(k, x - 20, y); mouseMove(k, x - 30, y); mouseMove(k, x - 20, y); mouseMove(k, x - 10, y);
            mouseMove(k, x + 10, y);
            mouseRelease(k, x + 10, y); wait(20);
            compare(take(), start + [prev, prev, next, next].join(" ; "));

            // A move to the right, or a move after the auto repeat starts, is a usual backspace
            mousePress(k, x, y); mouseMove(k, x + 30, y); mouseRelease(k, x + 30, y); wait(20);
            compare(take(), "|backspace");
            mousePress(k, x, y); wait(600); mouseMove(k, x - 30, y); mouseRelease(k, x - 30, y); wait(20);
            compare(take(), "|backspace");

            // Terminals do not select with Shift+Left
            keypad.terminalModeEnabled = true;
            verify(Keyboard.terminalMode);
            mousePress(k, x, y); mouseMove(k, x - 30, y); mouseRelease(k, x - 30, y); wait(20);
            compare(take(), "|backspace");
            keypad.terminalModeEnabled = false;
        }
    }
}
