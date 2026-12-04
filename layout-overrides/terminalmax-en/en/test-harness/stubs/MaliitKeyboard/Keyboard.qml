pragma Singleton
import QtQuick 2.4
QtObject {
    property bool terminalMode: false
    property int clipboardHistoryShown: 0
    function showClipboardHistory() { clipboardHistoryShown++; }
}
