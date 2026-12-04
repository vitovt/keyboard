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

// F1-F12: xterm escape sequences in terminal mode, real key events in other apps
ActionKey {
    property int number: 1

    readonly property var xtermSequences: ["\u001bOP", "\u001bOQ", "\u001bOR", "\u001bOS",
        "\u001b[15~", "\u001b[17~", "\u001b[18~", "\u001b[19~",
        "\u001b[20~", "\u001b[21~", "\u001b[23~", "\u001b[24~"]

    label: "F" + number
    shifted: label
    valueToSubmit: Keyboard.terminalMode ? xtermSequences[number - 1] : label
    action: Keyboard.terminalMode ? "" : "keysequence"
    textCenterOffset: 0
}
