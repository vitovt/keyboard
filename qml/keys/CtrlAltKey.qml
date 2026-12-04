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

// Tap: Ctrl/Alt for the next key ("Ctrl•"). Double tap: locked until the next tap ("Ctrl••").
ActionKey {
    property string modifier: "ctrl" // ctrl | alt

    readonly property bool latched: modifier === "alt" ? panel.altLatched : panel.ctrlLatched
    readonly property bool locked: modifier === "alt" ? panel.altLocked : panel.ctrlLocked
    property bool doubleClick: false

    label: (modifier === "alt" ? "Alt" : "Ctrl") + (locked ? "••" : (latched ? "•" : ""))
    shifted: label
    textCenterOffset: 0

    overridePressArea: true
    acceptDoubleClick: true

    function setState(newLatched, newLocked) {
        if (modifier === "alt") {
            panel.altLatched = newLatched;
            panel.altLocked = newLocked;
        } else {
            panel.ctrlLatched = newLatched;
            panel.ctrlLocked = newLocked;
        }
    }

    onPressed: {
        if (doubleClick) {
            doubleClick = false;
            return;
        }
        Feedback.keyPressed();
        if (locked)
            setState(false, false);
        else
            setState(!latched, false);
    }

    onDoubleClicked: {
        Feedback.keyPressed();
        setState(true, true);
        doubleClick = true;
    }
}
