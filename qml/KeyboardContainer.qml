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
import QtQuick.Window 2.0
import "languages/"
import "keys/"
import "keys/modifiers.js" as Modifiers
import MaliitKeyboard 2.0

Item {
    id: panel

    property int keyWidth: 0
    property int keyHeight: 0

    property bool autoCapsTriggered: false
    property bool delayedAutoCaps: false

    property string activeKeypadState: "NORMAL"

    property Item lastKeyPressed // Used for determining double click validity in PressArea

    // User choice; lives here so that it survives layout reloads
    property bool terminalModeEnabled: true
    readonly property bool terminalModeSupported: !!internal.activeKeypad
                                                  && internal.activeKeypad.terminalModeSupported === true

    Binding {
        target: Keyboard
        property: "terminalMode"
        value: panel.terminalModeEnabled && panel.terminalModeSupported
    }

    // One-shot Ctrl/Alt (latched); a double tap locks them, see CtrlAltKey
    property bool ctrlLatched: false
    property bool ctrlLocked: false
    property bool altLatched: false
    property bool altLocked: false

    function resetModifiers() {
        ctrlLatched = false;
        ctrlLocked = false;
        altLatched = false;
        altLocked = false;
    }

    // Sends a released key with the latched modifiers. manualShift: Shift is on and
    // not from auto capitals, so Shift + arrow selects text.
    function sendKey(text, action, manualShift) {
        var shift = manualShift === true;
        var mods = { ctrl: ctrlLatched, alt: altLatched, shift: shift, terminal: Keyboard.terminalMode };
        var modified = Modifiers.apply(text, action, mods);
        if (!modified) {
            event_handler.onKeyReleased(text, action);
            return;
        }
        event_handler.onKeyReleased(modified.text, modified.action);
        if (!ctrlLocked)
            ctrlLatched = false;
        if (!altLocked)
            altLatched = false;
        if (shift && Modifiers.isArrow(action) && activeKeypadState === "SHIFTED")
            activeKeypadState = "NORMAL";
    }

    state: "CHARACTERS"

    function closeExtendedKeys()
    {
        extendedKeysSelector.closePopover();
    }

    Loader {
        id: characterKeypadLoader
        objectName: "characterKeyPadLoader"
        anchors.fill: parent
        asynchronous: false
        source: panel.state === "CHARACTERS" ? internal.characterKeypadSource : internal.symbolKeypadSource
        onLoaded: {
            resetModifiers();
            if (delayedAutoCaps) {
                activeKeypadState = "SHIFTED";
                delayedAutoCaps = false;
            } else {
                activeKeypadState = "NORMAL";
            }
        }
    }

    Loader {
        id: emojiKeypadLoader
        objectName: "emojiKeypadLoader"
        anchors.fill: parent
        asynchronous: true
        active: panel.state === "EMOJI"
        source: "languages/Keyboard_emoji.qml"
    }

    // Shown above the keys in the word-ribbon slot; Keyboard.qml reserves the space.
    // It stays when terminal mode is off, so that its toggle can turn the mode on again.
    readonly property real terminalStripHeight: terminalStrip.visible ? terminalStrip.height : 0
    readonly property real terminalToggleWidth: terminalStrip.visible ? terminalStrip.exitWidth : 0
    onTerminalStripHeightChanged: fullScreenItem.reportKeyboardVisibleRect()

    TerminalStrip {
        id: terminalStrip
        objectName: "terminalStrip"
        visible: panel.terminalModeSupported && panel.state !== "EMOJI" && !fullScreenItem.cursorSwipe
        anchors.bottom: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.round(panel.keyHeight * 0.5)
    }

    ExtendedKeysSelector {
        id: extendedKeysSelector
        objectName: "extendedKeysSelector"
        anchors.fill: parent
    }

    Magnifier {
        id: magnifier
        shown: false
    }

    states: [
        State {
            name: "CHARACTERS"
            PropertyChanges {
                target: characterKeypadLoader
                visible: true
            }
        },
        State {
            name: "SYMBOLS"
            PropertyChanges {
                target: characterKeypadLoader
                visible: true
            }
        },
        State {
            name: "EMOJI"
            PropertyChanges {
                target: characterKeypadLoader
                visible: false
            }
        }
    ]

    onStateChanged: {
        Keyboard.keyboardState = state
    }

    QtObject {
        id: internal

        property Item activeKeypad: characterKeypadLoader.item
        property string characterKeypadSource: loadLayout(Keyboard.contentType,
                                                          Keyboard.activeLanguage)
        property string symbolKeypadSource: activeKeypad ? activeKeypad.symbols : ""

        onCharacterKeypadSourceChanged: {
            panel.state = "CHARACTERS";
        }

        function loadLayout(contentType, activeLanguage)
        {
            var language = activeLanguage.toLowerCase();
            if (!Keyboard.languageIsSupported(language)) {
                // If we don't have a layout for this specific locale 
                // check more generic locale
                language = language.slice(0,2);
            }

            if (!Keyboard.languageIsSupported(language)) {
                console.log("Language '" + language + "' not supported - using 'en' instead");
                Keyboard.activeLanguage = "en";
                language = "en";
            }

            // NumberContentType
            if (contentType === 1) {
                canvas.layoutId = "number";
                return "languages/Keyboard_numbers.qml";
            }

            // PhoneNumberContentType
            if (contentType === 2) {
                canvas.layoutId = "telephone";
                return "languages/Keyboard_telephone.qml";
            }

            // EmailContentType
            if (contentType === 3) {
                canvas.layoutId = "email";
                return Keyboard.currentPluginPath + "/Keyboard_" + language + "_email.qml";
            }

            // UrlContentType
            if (contentType === 4) {
                canvas.layoutId = "url";
                return Keyboard.currentPluginPath + "/Keyboard_" + language + "_url_search.qml";
            }

            // FreeTextContentType used as fallback
            canvas.layoutId = "freetext";
            return Keyboard.currentPluginPath + "/Keyboard_" + language + ".qml";
        }
    }
}
