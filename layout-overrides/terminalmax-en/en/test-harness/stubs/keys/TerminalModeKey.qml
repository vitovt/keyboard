import QtQuick 2.4
ActionKey {
    label: panel.terminalModeEnabled ? ">_ on" : ">_ off"
    shifted: label
    overridePressArea: true
    onPressed: panel.terminalModeEnabled = !panel.terminalModeEnabled
}
