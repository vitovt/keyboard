pragma Singleton
import QtQuick 2.4
QtObject {
    property bool terminalMode: false
    property int contentType: 0
    property string activeLanguage: "en"
    property var enabledLanguages: ["en", "uk"]
    property bool enableMagnifier: true
    property string keyboardState: ""
    // The terminalmax-en override preset
    property string currentPluginPath: Qt.resolvedUrl("../../../../layout-overrides/terminalmax-en/en")
    property var actionKeyOverride: null
    property bool animationEnabled: false
    function languageIsSupported(l) { return true; }
    function selectNextLanguage() {}
    function hide() {}
    function showSystemSettings() {}
}
