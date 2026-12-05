/*
 * EnPad: shared English keypad. Keyboard_en*.qml are one-line wrappers around it.
 * Ctrl/Alt, F-keys, terminal mode and the terminal strip come from the core keys module.
 *
 *  ABC                                  ?123 (one page)                 Fn
 *  q w e r t y u i o p                  1 2 3 4 5 6 7 8 9 0              F1 … F10
 *   a s d f g h j k l [ ↵ ]              - = [ ] \ ; ' / ` [ ↵ ]          F11 F12 Home End PgUp PgDn Ins Del Paste [ ↵ ]
 *  ⇧ Ctrl z x c v b n m ↑ ⌫             ! @ # $ % & * ( ) ↑ ⌫            ?123 Ctrl Alt Esc Tab ⇧Tab ^C ^D ^Z ↑ ⌫
 *  ?123 🌐 , [ space ] . ← ↓ →          ABC 🌐 , [ space ] . ← ↓ →        ABC 🌐 , [ space ] . ← ↓ →
 *
 * Bottom-left key: tap = ?123 or ABC, flick up = Fn (from Fn: ?123).
 * ↵ ⌫ ↑ arrows , space . never move between pages.
 * url variant: "/" instead of "," and ".com" beside space. email variant: "@" and ".com".
 */

import QtQuick 2.4

import MaliitKeyboard 2.0

import keys 1.0

KeyPad {
    id: pad

    anchors.fill: parent

    content: contentRoot
    symbols: "languages/Keyboard_symbols.qml"   // not used: ?123 is a local page below
    terminalModeSupported: variant === "text"

    property string variant: "text"              // text | url | email
    property string page: "ABC"                  // ABC | SYM | FN  (not "layer": that is a FINAL Item property)

    readonly property real u: panel.keyWidth
    readonly property string leftOfSpace: variant === "url" ? "/" : (variant === "email" ? "@" : ",")

    onPageChanged: panel.activeKeypadState = "NORMAL"

    // ---------------------------------------------------------------- key data
    readonly property var row1: [
        { l: "q", x: ["1"] }, { l: "w", x: ["2"] }, { l: "e", x: ["3", "è", "é", "ê", "ë", "€"] },
        { l: "r", x: ["4"] }, { l: "t", x: ["5", "þ"] }, { l: "y", x: ["6", "ý", "¥"] },
        { l: "u", x: ["7", "û", "ù", "ú", "ü"] }, { l: "i", x: ["8", "î", "ï", "ì", "í"] },
        { l: "o", x: ["9", "ö", "ô", "ò", "ó"] }, { l: "p", x: ["0"] } ]
    readonly property var row2: [
        { l: "a", x: ["ä", "à", "â", "á", "å", "æ"] }, { l: "s", x: ["ß", "$"], xs: ["$"] },
        { l: "d", x: ["ð"] }, { l: "f" }, { l: "g" }, { l: "h" }, { l: "j" }, { l: "k" }, { l: "l" } ]
    readonly property var row3: [
        { l: "z" }, { l: "x" }, { l: "c", x: ["ç"] }, { l: "v" }, { l: "b" }, { l: "n", x: ["ñ"] }, { l: "m" } ]

    function shiftedList(d) {
        if (d.xs) return d.xs;
        if (!d.x) return undefined;
        return d.x.map(function (s) { return s.toUpperCase(); });
    }

    // ---------------------------------------------------------------- layout
    Item {
        id: contentRoot

        anchors.fill: parent

        property real numberOfRows: 4
        property int maxNrOfKeys: 11            // 1 unit = panel.width / 11

        // ================= ABC
        Column {
            anchors.fill: parent
            spacing: 0
            visible: pad.page === "ABC"

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Repeater {
                    model: pad.row1
                    CharKey {
                        width: pad.u * 1.1
                        label: modelData.l; shifted: modelData.l.toUpperCase()
                        extended: modelData.x; extendedShifted: pad.shiftedList(modelData)
                    }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Item { width: pad.u * 0.5; height: panel.keyHeight }
                Repeater {
                    model: pad.row2
                    CharKey {
                        width: pad.u
                        label: modelData.l; shifted: modelData.l.toUpperCase()
                        extended: modelData.x; extendedShifted: pad.shiftedList(modelData)
                    }
                }
                ReturnKey { width: pad.u * 1.5 }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                ShiftKey { width: pad.u }
                CtrlAltKey { width: pad.u }
                Repeater {
                    model: pad.row3
                    CharKey {
                        width: pad.u
                        label: modelData.l; shifted: modelData.l.toUpperCase()
                        extended: modelData.x; extendedShifted: pad.shiftedList(modelData)
                    }
                }
                ArrowKey { direction: "up"; width: pad.u }
                BackspaceKey { width: pad.u }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                ActionKey {
                    width: pad.u * 1.25
                    label: "?123"; shifted: label; annotation: "Fn"; textCenterOffset: 0
                    overridePressArea: true
                    onPressed: Feedback.keyPressed()
                    onReleased: pad.page = flicked ? "FN" : "SYM"
                }
                LanguageKey { width: pad.u }
                CharKey {
                    width: pad.u
                    label: pad.leftOfSpace; shifted: label
                    extended: pad.variant === "text" ? ["'", "\"", "(", ")"] : undefined
                    extendedShifted: extended
                }
                SpaceKey { width: pad.u * (pad.variant === "text" ? 3.75 : 2.75); noMagnifier: true }
                UrlKey {
                    visible: pad.variant !== "text"
                    width: visible ? pad.u : 0
                    label: ".com"; extended: [".co.uk", ".net", ".org", ".edu", ".gov", ".ac.uk"]
                }
                CharKey {
                    width: pad.u
                    label: "."; shifted: "."
                    extended: ["?", "!", ":", ";", "-", "…"]; extendedShifted: extended
                }
                ArrowKey { direction: "left";  width: pad.u }
                ArrowKey { direction: "down";  width: pad.u }
                ArrowKey { direction: "right"; width: pad.u }
            }
        }

        // ================= ?123 (one page, US Shift pairs on flick / long-press)
        Column {
            anchors.fill: parent
            spacing: 0
            visible: pad.page === "SYM"

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Repeater {
                    model: [["1","!"],["2","@"],["3","#"],["4","$"],["5","%"],["6","^"],["7","&"],["8","*"],["9","("],["0",")"]]
                    CharKey {
                        width: pad.u * 1.1
                        label: modelData[0]; shifted: modelData[0]
                        extended: [modelData[1]]; extendedShifted: [modelData[1]]
                    }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Item { width: pad.u * 0.5; height: panel.keyHeight }
                Repeater {
                    model: [["-","_"],["=","+"],["[","{"],["]","}"],["\\","|"],[";",":"],["'","\""],["/","?"],["`","~"]]
                    CharKey {
                        width: pad.u
                        label: modelData[0]; shifted: modelData[0]
                        extended: [modelData[1]]; extendedShifted: [modelData[1]]
                    }
                }
                ReturnKey { width: pad.u * 1.5 }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Repeater {
                    model: ["!", "@", "#", "$", "%", "&", "*", "(", ")"]
                    CharKey { width: pad.u; label: modelData; shifted: modelData }
                }
                ArrowKey { direction: "up"; width: pad.u }
                BackspaceKey { width: pad.u }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                ActionKey {
                    width: pad.u * 1.25
                    label: "ABC"; shifted: label; annotation: "Fn"; textCenterOffset: 0
                    overridePressArea: true
                    onPressed: Feedback.keyPressed()
                    onReleased: pad.page = flicked ? "FN" : "ABC"
                }
                LanguageKey { width: pad.u }
                CharKey { width: pad.u; label: ","; shifted: ","; extended: ["<"]; extendedShifted: ["<"] }
                SpaceKey {
                    width: pad.u * 3.75; noMagnifier: true
                    onKeySent: pad.page = "ABC"
                }
                CharKey { width: pad.u; label: "."; shifted: "."; extended: [">"]; extendedShifted: [">"] }
                ArrowKey { direction: "left";  width: pad.u }
                ArrowKey { direction: "down";  width: pad.u }
                ArrowKey { direction: "right"; width: pad.u }
            }
        }

        // ================= Fn
        Column {
            anchors.fill: parent
            spacing: 0
            visible: pad.page === "FN"

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Repeater {
                    model: 10
                    FunctionKey { number: index + 1; width: pad.u * 1.1 }
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Item { width: pad.u * 0.5; height: panel.keyHeight }
                FunctionKey { number: 11; width: pad.u }
                FunctionKey { number: 12; width: pad.u }
                SequenceKey { label: "Home"; width: pad.u }
                SequenceKey { label: "End";  width: pad.u }
                SequenceKey { label: "PgUp"; width: pad.u }
                SequenceKey { label: "PgDn"; sequence: "PgDown"; width: pad.u }
                SequenceKey { label: "Ins";  width: pad.u }
                SequenceKey { label: "Del";  width: pad.u }
                // Flick up: the clipboard history (Klipper) of Plasma
                ActionKey {
                    width: pad.u
                    label: "Paste"; shifted: label; annotation: "Clip"; textCenterOffset: 0
                    overridePressArea: true
                    onPressed: Feedback.keyPressed()
                    onReleased: {
                        if (flicked)
                            Keyboard.showClipboardHistory();
                        else
                            event_handler.onKeyReleased("", "paste");
                    }
                }
                ReturnKey { width: pad.u * 1.5 }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                ActionKey {
                    width: pad.u
                    label: "?123"; shifted: label; textCenterOffset: 0
                    overridePressArea: true
                    onPressed: { Feedback.keyPressed(); pad.page = "SYM"; }
                }
                CtrlAltKey { width: pad.u }
                CtrlAltKey { modifier: "alt"; width: pad.u }
                SequenceKey { label: "Esc"; width: pad.u }
                InsertKey { label: "Tab"; submitText: "\t"; width: pad.u }
                SequenceKey { label: "⇧Tab"; sequence: "Shift+Tab"; width: pad.u }
                InsertKey { label: "^C"; submitText: "\u0003"; width: pad.u }
                InsertKey { label: "^D"; submitText: "\u0004"; width: pad.u }
                InsertKey { label: "^Z"; submitText: "\u001a"; width: pad.u }
                ArrowKey { direction: "up"; width: pad.u }
                BackspaceKey { width: pad.u }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                ActionKey {
                    width: pad.u * 1.25
                    label: "ABC"; shifted: label; annotation: "?123"; textCenterOffset: 0
                    overridePressArea: true
                    onPressed: Feedback.keyPressed()
                    onReleased: pad.page = flicked ? "SYM" : "ABC"
                }
                LanguageKey { width: pad.u }
                CharKey { width: pad.u; label: ","; shifted: "," }
                SpaceKey { width: pad.u * 3.75; noMagnifier: true }
                CharKey { width: pad.u; label: "."; shifted: "." }
                ArrowKey { direction: "left";  width: pad.u }
                ArrowKey { direction: "down";  width: pad.u }
                ArrowKey { direction: "right"; width: pad.u }
            }
        }
    }
}
