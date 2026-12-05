pragma Singleton
import QtQuick 2.4
QtObject {
    property bool terminalMode: false
    property int contentType: 0
    property string activeLanguage: "en"
    property var enabledLanguages: ["en", "uk"]
    property bool enableMagnifier: true
    property string keyboardState: ""
    // Empty: the terminalmax-en override preset. Else: <pluginRoot>/<activeLanguage>/qml
    property string pluginRoot: ""
    property string currentPluginPath: pluginRoot !== "" ? pluginRoot + "/" + activeLanguage + "/qml"
                                       : Qt.resolvedUrl("../../../../layout-overrides/terminalmax-en/en")
    property var actionKeyOverride: null
    property bool animationEnabled: false
    function languageIsSupported(l) { return true; }
    function selectNextLanguage() {}
    function hide() {}
    function showSystemSettings() {}
    property int clipboardHistoryShown: 0
    function showClipboardHistory() { clipboardHistoryShown++; }
    property int graphemesLeft: 3
    function graphemesLeftOfCursor() { return graphemesLeft; }
}
