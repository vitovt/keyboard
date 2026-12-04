import QtQuick 2.4
ActionKey {
    property string direction
    property var handler: null
    label: ({up:"↑",down:"↓",left:"←",right:"→"})[direction]
    shifted: label
    action: direction
    allowPreeditHandler: handler !== null && handler.anyModifier
    preeditHandler: handler
}
