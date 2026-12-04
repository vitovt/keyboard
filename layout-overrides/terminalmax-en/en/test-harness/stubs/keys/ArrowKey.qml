import QtQuick 2.4
ActionKey {
    property string direction
    label: ({up:"↑",down:"↓",left:"←",right:"→"})[direction]
    shifted: label
    action: direction
}
