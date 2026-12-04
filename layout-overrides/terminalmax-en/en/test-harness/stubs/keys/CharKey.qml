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
    property string valueToSubmit: panel.activeKeypadState === "NORMAL" ? label : shifted
    property string action: ""
    property bool noMagnifier: false
    property bool skipAutoCaps: false
    property real textCenterOffset: 0
    property bool overridePressArea: false
    property bool acceptDoubleClick: false
    property bool flicked: false
    property string annotation: ""
    property bool isAction: false
    signal pressed()
    signal released()
    signal keySent(string key)
    width: panel.keyWidth
    height: panel.keyHeight
    // tap(longIdx)         → normal tap (longIdx ≥ 0 selects extended key by index)
    // tap(undefined, true) → flick up (sends extended[0] without a long-press wait)
    function tap(longIdx, flick) {
        flicked = !!flick;
        pressed();
        if (overridePressArea) { released(); flicked = false; return; }
        var v = valueToSubmit;
        var m = panel.activeKeypadState === "NORMAL" ? extended : extendedShifted;
        if (flick) {
            if (m && m.length > 0 && typeof m[0] === "string") v = m[0];
        } else if (longIdx !== undefined && longIdx >= 0) {
            v = m[longIdx];
        }
        if (!skipAutoCaps && panel.activeKeypadState === "SHIFTED") panel.activeKeypadState = "NORMAL";
        released();
        panel.sendKey(v, action);
        keySent(v);
        flicked = false;
    }
    Rectangle {
        anchors.fill: parent; anchors.margins: 3; radius: 4
        color: key.isAction ? "#d3d6d9" : "#e3e5e7"; border.color: "#a9aeb3"
        Text { anchors.centerIn: parent; text: panel.activeKeypadState === "NORMAL" ? key.label : key.shifted; font.pixelSize: Math.min(parent.height * 0.42, 30) }
        Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 4; color: "#666"; font.pixelSize: 13
               text: key.annotation !== "" ? key.annotation : (key.extended && key.extended[0] ? key.extended[0] : "") }
    }
}
