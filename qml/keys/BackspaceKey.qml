/*
 * Copyright 2013 Canonical Ltd.
 *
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

ActionKey {
    id: backspaceKey

    iconNormal: "edit-clear-symbolic";
    iconShifted: "edit-clear-symbolic";
    iconCapsLock: "edit-clear-symbolic";
    action: "backspace";

    overridePressArea: true

    MouseArea {
        id: deleteArea
        anchors.fill: parent

        // Swipe deletion: a move of Device.gu(2) to the left, before the auto repeat
        // starts, selects text left of the cursor, one character per Device.gu(1).
        // A move to the right makes the selection smaller. The release deletes the
        // selection; with no selection, it deletes nothing. Not in terminal mode,
        // because terminals do not select with Shift+Left.
        property bool swipe: false
        property int selected: 0
        property int selectable: 0
        property real startX

        // Keep the touch when the finger leaves the key
        preventStealing: swipe

        // The same as backspace_auto_repeat_delay of the editor: after it, a hold repeats
        Timer {
            id: swipeWindow
            interval: 500
        }

        function sendStep(direction) {
            if (direction === "left" && selected < selectable) {
                selected++;
                event_handler.onKeyReleased("SelectPreviousChar", "keysequence");
            } else if (direction === "right" && selected > 0) {
                selected--;
                event_handler.onKeyReleased("SelectNextChar", "keysequence");
            }
        }

        function track() {
            if (!pressed) {
                return;
            }
            if (!swipe && swipeWindow.running && !Keyboard.terminalMode
                    && startX - mouseX > Device.gu(2)) {
                swipe = true;
                selected = 0;
                // Read before the commit below: the preedit is still apart from the text
                selectable = Keyboard.graphemesLeftOfCursor();
                event_handler.onKeyExited("", "backspace");
                event_handler.onKeyReleased("", "commit");
                // From the press point, so that the first character is selected at once
                fullScreenItem.prevSwipePositionX = startX;
                fullScreenItem.prevSwipePositionY = mouseY;
            }
            if (swipe) {
                fullScreenItem.processSwipe(mouseX, mouseY, sendStep);
            }
        }

        onPressed: {
            Feedback.keyPressed();
            backspaceKey.currentlyPressed = true;
            swipe = false;
            startX = mouseX;
            swipeWindow.restart();
            event_handler.onKeyPressed("", "backspace");
        }
        onReleased: {
            backspaceKey.currentlyPressed = false;
            swipeWindow.stop();
            if (!swipe) {
                event_handler.onKeyReleased("", "backspace");
                backspaceKey.keySent("");
            } else if (selected > 0) {
                event_handler.onKeyReleased("Backspace", "keysequence");
            }
            swipe = false;
        }
        onCanceled: {
            backspaceKey.currentlyPressed = false;
            swipeWindow.stop();
            if (!swipe) {
                event_handler.onKeyExited("", "backspace");
            }
            swipe = false;
        }

        onMouseXChanged: track()
        onMouseYChanged: track()
    }
}
