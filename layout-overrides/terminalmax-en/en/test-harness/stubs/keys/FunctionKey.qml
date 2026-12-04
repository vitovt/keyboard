import QtQuick 2.4
import MaliitKeyboard 2.0
ActionKey {
    property int number: 1
    label: "F" + number
    shifted: label
    valueToSubmit: Keyboard.terminalMode ? "<xterm F" + number + ">" : label
    action: Keyboard.terminalMode ? "" : "keysequence"
}
