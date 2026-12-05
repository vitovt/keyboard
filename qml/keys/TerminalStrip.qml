/*
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU Lesser General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Lesser General Public License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.4

import MaliitKeyboard 2.0

// Terminal keys in the word-ribbon slot. Symbol keys type the first symbol;
// a flick up or a long press types the second one.
// When terminal mode is off, only the dimmed toggle on the right stays and
// the word ribbon fills the rest of the slot (see Keyboard.qml).
Item {
    id: strip

    readonly property real exitWidth: panel.keyWidth * 0.6
    readonly property real keyWidth: (width - exitWidth) / 12
    readonly property real fontSize: height * 0.55
    readonly property real rowMargin: height * 0.1

    Row {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        visible: Keyboard.terminalMode

        SequenceKey {
            label: "Esc"
            width: strip.keyWidth; height: strip.height; visualHeight: strip.height
            fontSize: strip.fontSize; rowMargin: strip.rowMargin
        }
        InsertKey {
            label: "Tab"; submitText: "\t"
            width: strip.keyWidth; height: strip.height; visualHeight: strip.height
            fontSize: strip.fontSize; rowMargin: strip.rowMargin
        }
        CtrlAltKey {
            modifier: "alt"
            width: strip.keyWidth; height: strip.height; visualHeight: strip.height
            fontSize: strip.fontSize; rowMargin: strip.rowMargin
        }
        Repeater {
            model: [["|", "&"], ["/", "\\"], ["-", "_"], ["~", "`"], ["\"", "'"],
                    ["$", "#"], ["*", "?"], ["=", "+"], [">", "<"]]
            CharKey {
                // Both symbols on the face: the corner hint is too small at this height
                label: modelData[0] + " " + modelData[1]
                shifted: label
                valueToSubmit: modelData[0]
                annotation: " "
                extended: [modelData[1]]
                extendedShifted: extended
                skipAutoCaps: true
                width: strip.keyWidth; height: strip.height; visualHeight: strip.height
                fontSize: strip.fontSize; rowMargin: strip.rowMargin
            }
        }
    }

    // On the right, so that Esc is in the corner as on a hardware keyboard
    TerminalModeKey {
        objectName: "terminalModeToggle"
        label: ">_"
        anchors.right: parent.right
        opacity: Keyboard.terminalMode ? 1 : 0.4
        width: strip.exitWidth; height: strip.height; visualHeight: strip.height
        fontSize: strip.fontSize; rowMargin: strip.rowMargin
    }
}
