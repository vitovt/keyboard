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

import QtQuick.Controls 2.12
import QtQuick.Window 2.12
import MaliitKeyboard 2.0

import "languages.js" as Languages
import "modifiers.js" as Modifiers

ActionKey {
    id: spaceKey

    label: " ";
    shifted: " ";

    action: "space"
    switchBackFromSymbols: true

    overridePressArea: true

    Rectangle {
        anchors.margins: 8
        anchors.fill: parent
        color: "#888888"
        radius: 8 / Screen.devicePixelRatio
        opacity: spaceKey.currentlyPressed ? 0.0 : 0.25
    }

    Label {
        anchors.centerIn: parent
        font.weight: Font.Light
        opacity: 0.6
        font.pixelSize: parent.fontSize * 0.6
        text: Languages.languageIdToName(Keyboard.activeLanguage)
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        id: swipeArea
        anchors.fill: parent

        // Quick cursor swipe: a horizontal move of Device.gu(2) starts it before the
        // press-and-hold cursor mode. Then the cursor follows the finger in all four
        // directions, also outside the space key, until the release. A Shift that the
        // user pressed selects text. A release does not type a space.
        property bool quickSwipe: false
        property bool quickSelect: false
        property real startX

        // Keep the touch when the finger leaves the space key, also downwards
        preventStealing: quickSwipe

        function sendStep(direction) {
            var modified = Modifiers.apply("", direction, { ctrl: false, alt: false, shift: quickSelect,
                                                           terminal: Keyboard.terminalMode });
            if (modified) {
                event_handler.onKeyReleased(modified.text, modified.action);
            } else {
                event_handler.onKeyReleased("", direction);
            }
        }

        function track() {
            if (fullScreenItem.cursorSwipe) {
                fullScreenItem.processSwipe(mouseX, mouseY);
                return;
            }
            if (!pressed) {
                return;
            }
            if (!quickSwipe && Math.abs(mouseX - startX) > Device.gu(2)) {
                quickSwipe = true;
                quickSelect = panel.activeKeypadState !== "NORMAL" && !panel.autoCapsTriggered;
                // The gesture uses up a one-shot Shift; Caps Lock stays
                if (quickSelect && panel.activeKeypadState === "SHIFTED") {
                    panel.activeKeypadState = "NORMAL";
                }
                fullScreenItem.prevSwipePositionX = mouseX;
                fullScreenItem.prevSwipePositionY = mouseY;
            }
            if (quickSwipe) {
                fullScreenItem.processSwipe(mouseX, mouseY, sendStep);
            }
        }

        onPressAndHold: {
            if (quickSwipe) {
                return;
            }
            fullScreenItem.prevSwipePositionX = mouseX
            fullScreenItem.prevSwipePositionY = mouseY
            fullScreenItem.cursorSwipe = true
            spaceKey.currentlyPressed = false
        }

        onPressed: {
            Feedback.keyPressed()
            spaceKey.currentlyPressed = true
            fullScreenItem.timerSwipe.stop()
            quickSwipe = false
            startX = mouseX
        }
        onReleased: {
            if (fullScreenItem.cursorSwipe) {
                fullScreenItem.timerSwipe.restart()
            } else if (quickSwipe) {
                quickSwipe = false
                spaceKey.currentlyPressed = false
            } else {
                spaceKey.currentlyPressed = false
                panel.sendKey("", "space")
                spaceKey.keySent(" ")
                if (switchBackFromSymbols && panel.state === "SYMBOLS") {
                    panel.state = "CHARACTERS"
                }
            }
        }
        onCanceled: {
            quickSwipe = false
            spaceKey.currentlyPressed = false
        }

        onMouseXChanged: track()
        onMouseYChanged: track()
    }

}
