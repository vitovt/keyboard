import QtQuick 2.4
Item {
    id: keyPadRoot
    property var content
    property string symbols: ""
    property bool terminalModeSupported: false
    Component.onCompleted: { calculateKeyWidth(); calculateKeyHeight(); }
    onWidthChanged: calculateKeyWidth()
    onHeightChanged: calculateKeyHeight()
    function calculateKeyWidth() { panel.keyWidth = panel.width / content.maxNrOfKeys; }
    function calculateKeyHeight() { panel.keyHeight = panel.height / content.numberOfRows; }
}
