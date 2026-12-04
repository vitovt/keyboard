import QtQuick 2.4
Item {
    id: key
    objectName: "key"
    property string label: ""
    property string shifted: ""
    property var extended
    property var extendedShifted
    property bool leftSide: false
    property bool rightSide: false
    property bool allowPreeditHandler: false
    property var preeditHandler: null
    property string valueToSubmit: panel.activeKeypadState === "NORMAL" ? label : shifted
    property string action: ""
    property bool noMagnifier: false
    property bool skipAutoCaps: false
    property real textCenterOffset: 0
    property bool overridePressArea: false
    property string annotation: ""
    property bool isAction: false
    signal pressed()
    signal released()
    width: panel.keyWidth
    height: panel.keyHeight
    // tap(longIdx)         → normal tap (longIdx ≥ 0 selects extended key by index)
    // tap(undefined, true) → flick up (sends extended[0] without a long-press wait)
    function tap(longIdx, flick) {
        pressed();
        if (overridePressArea) { released(); return; }
        var v = valueToSubmit;
        if (flick) {
            var fm = panel.activeKeypadState === "NORMAL" ? extended : extendedShifted;
            if (fm && fm.length > 0 && typeof fm[0] === "string") v = fm[0];
        } else if (longIdx !== undefined && longIdx >= 0) {
            var m = panel.activeKeypadState === "NORMAL" ? extended : extendedShifted;
            v = m[longIdx];
        }
        if (panel.activeKeypadState === "SHIFTED") panel.activeKeypadState = "NORMAL";
        if (allowPreeditHandler && preeditHandler) { preeditHandler.onKeyReleased(v, action); return; }
        event_handler.onKeyReleased(v, action);
        released();
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: 3; radius: 4
        color: key.isAction ? "#d3d6d9" : "#e3e5e7"; border.color: "#a9aeb3"
        Text { anchors.centerIn: parent; text: panel.activeKeypadState === "NORMAL" ? key.label : key.shifted; font.pixelSize: Math.min(parent.height * 0.42, 30) }
        Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 4; color: "#666"; font.pixelSize: 13
               text: key.annotation !== "" ? key.annotation : (key.extended && key.extended[0] ? key.extended[0] : "") }
    }
}
