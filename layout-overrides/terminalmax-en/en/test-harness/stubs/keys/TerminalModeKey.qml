import QtQuick 2.4
ActionKey {
    label: ">_"
    shifted: label
    overridePressArea: true
    onPressed: panel.terminalModeEnabled = !panel.terminalModeEnabled
}
