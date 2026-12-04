import QtQuick 2.4
import MaliitKeyboard 2.0
Item {
    id: panel
    width: 1536; height: 440
    property real keyWidth: 100
    property real keyHeight: 100
    property string activeKeypadState: "NORMAL"
    property bool autoCapsTriggered: false
    // Stand-in for the core keyboard container: modifier state and terminal mode
    property bool terminalModeEnabled: true
    property bool ctrlLatched: false
    property bool altLatched: false
    Binding {
        target: Keyboard; property: "terminalMode"
        value: panel.terminalModeEnabled && !!loader.item && loader.item.terminalModeSupported
    }
    // The real rules are in the core keys/modifiers.js; here only the latched modifiers are shown
    function sendKey(text, action) {
        var mods = (ctrlLatched ? "Ctrl+" : "") + (altLatched ? "Alt+" : "");
        var arrow = ["left", "right", "up", "down"].indexOf(action) >= 0;
        if (mods !== "" && (arrow || action === "" || action === "space")) {
            event_handler.onKeyReleased(mods + text, action);
            ctrlLatched = false; altLatched = false;
            return;
        }
        event_handler.onKeyReleased(text, action);
    }
    Rectangle { anchors.fill: parent; color: "#eff0f1" }
    Loader { id: loader; objectName: "loader"; anchors.fill: parent; source: layoutUrl }
    function allKeys(item, out) {
        out = out || [];
        for (var i = 0; i < item.children.length; ++i) {
            var c = item.children[i];
            if (c.objectName === "key" && c.visible && isVisible(c)) out.push(c);
            allKeys(c, out);
        }
        return out;
    }
    function isVisible(c) { while (c) { if (!c.visible) return false; c = c.parent; } return true; }
    function tap(lbl, longIdx, flick) {
        var ks = allKeys(loader.item);
        for (var i = 0; i < ks.length; ++i) if (ks[i].label === lbl) { ks[i].tap(longIdx, flick); return true; }
        console.log("NOKEY " + lbl); return false;
    }
    function geometry() {
        var ks = allKeys(loader.item), s = [];
        for (var i = 0; i < ks.length; ++i) { var p = ks[i].mapToItem(panel, 0, 0); s.push(ks[i].label + "@" + Math.round(p.x) + "," + Math.round(p.y) + "," + Math.round(ks[i].width) + "x" + Math.round(ks[i].height)); }
        return s.join(" ");
    }
    function pg() { return loader.item.page + (Keyboard.terminalMode ? "/term" : "/prose"); }
}
