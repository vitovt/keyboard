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

// Turns terminal mode on or off for all layouts that support it. Dimmed when off.
ActionKey {
    label: ">_"
    shifted: label
    opacity: panel.terminalModeEnabled ? 1 : 0.4
    textCenterOffset: 0

    overridePressArea: true

    onPressed: {
        Feedback.keyPressed();
        panel.terminalModeEnabled = !panel.terminalModeEnabled;
    }
}
