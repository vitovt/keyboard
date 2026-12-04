/*
 * EnPad — shared English keypad for the user override layouts ("Proposal A", drop-in edition).
 * Keyboard_en*.qml are one-line wrappers around it, so text, URL and e-mail fields get the
 * same geometry. Built only from keys your current override files already use.
 *
 *  terminal strip (terminal mode only, full-height 5th row):
 *  >_  Esc  Tab  Alt  |&  /\  -_  ~`  "'  $#  *?  =+  ><        (2nd char = long-press)
 *
 *  ABC                                  ?123 (one page)                 Fn
 *  q w e r t y u i o p                  1 2 3 4 5 6 7 8 9 0              F1 … F10
 *   a s d f g h j k l [ ↵ ]              - = [ ] \ ; ' / ` [ ↵ ]          F11 F12 Home End PgUp PgDn Ins Del Paste [ ↵ ]
 *  ⇧ Ctrl z x c v b n m ↑ ⌫             Fn @ # $ % & * ( ) ↑ ⌫            ?123 Ctrl Alt Esc Tab >_ ^C ^D ^Z ↑ ⌫
 *  ?123 🌐 , [ space ] . ← ↓ →          ABC 🌐 , [ space ] . ← ↓ →        ABC 🌐 , [ space ] . ← ↓ →
 *
 * Rules: bottom-left always goes home (ABC). ↵ ⌫ ↑ arrows , space . never move between layers.
 * url variant: "/" instead of ","  and ".com" beside space.  email variant: "@" and ".com".
 */

import QtQuick 2.4

import MaliitKeyboard 2.0

import keys 1.0
import "." as Terminal

KeyPad {
    id: pad

    anchors.fill: parent

    content: contentRoot
    symbols: "languages/Keyboard_symbols.qml"   // not used: ?123 is a local layer below

    property string variant: "text"              // text | url | email
    property string page: "ABC"                  // ABC | SYM | FN  (not "layer": that is a FINAL Item property)
    property bool terminalMode: variant === "text"
    property bool ctrlLatched: false
    property bool altLatched: false
    readonly property bool anyModifier: ctrlLatched || altLatched

    readonly property real u: panel.keyWidth
    readonly property string leftOfSpace: variant === "url" ? "/" : (variant === "email" ? "@" : ",")

    onPageChanged: {
        panel.activeKeypadState = "NORMAL";
        ctrlLatched = false;
        altLatched = false;
    }

    // ---------------------------------------------------------------- modifiers
    function controlChar(k) {
        var c = k.toLowerCase();
        var code = c.charCodeAt(0);
        if (c.length === 1 && code >= 97 && code <= 122)
            return String.fromCharCode(code - 96);
        var map = { " ": "\u0000", "@": "\u0000", "2": "\u0000", "[": "\u001b", "3": "\u001b",
                    "\\": "\u001c", "4": "\u001c", "]": "\u001d", "5": "\u001d",
                    "^": "\u001e", "6": "\u001e", "_": "\u001f", "/": "\u001f", "7": "\u001f",
                    "?": "\u007f", "8": "\u007f" };
        return map.hasOwnProperty(c) ? map[c] : "";
    }

    // Called by ModCharKey (preeditHandler) while Ctrl/Alt is latched, or always for alwaysRoute keys
    function onKeyReleased(keyToSend, action) {
        var ctrl = ctrlLatched;
        var alt = altLatched;
        ctrlLatched = false;
        altLatched = false;

        if (!ctrl && !alt) {
            event_handler.onKeyReleased(keyToSend, action);
        } else if (action === "left" || action === "right" || action === "up" || action === "down") {
            // Arrow key with modifier
            if (terminalMode) {
                // Ctrl/Alt + left/right = readline word-jump (ESC b / ESC f).
                // Ctrl/Alt + up/down = plain arrow (no universal terminal binding).
                if (action === "left" || action === "right")
                    event_handler.onKeyReleased("\u001b" + (action === "left" ? "b" : "f"), "");
                else
                    event_handler.onKeyReleased("", action);
            } else {
                // Prose: real Ctrl+Left / Alt+Right etc. for word-jump and history navigation.
                var arrowName = action.charAt(0).toUpperCase() + action.slice(1);
                var arrowSeq = (ctrl ? "Ctrl+" : "") + (alt ? "Alt+" : "") + arrowName;
                event_handler.onKeyReleased(arrowSeq, "keysequence");
            }
        } else if (terminalMode) {
            // Terminal: Ctrl = control character, Alt = ESC prefix ("meta sends escape").
            // Alt+. = last argument, Alt+b / Alt+f = word left / right in bash, zsh and fish.
            var out = keyToSend;
            if (ctrl) {
                var cc = controlChar(keyToSend);
                if (cc !== "")
                    out = cc;
            }
            if (alt)
                out = "\u001b" + out;
            event_handler.onKeyReleased(out, "");
        } else {
            // GUI apps need real key events. Test "Ctrl+C" with a TerminalSequenceKey first (README).
            var shiftOn = keyToSend !== keyToSend.toLowerCase();
            var seq = (ctrl ? "Ctrl+" : "") + (alt ? "Alt+" : "") + (shiftOn ? "Shift+" : "") + keyToSend.toUpperCase();
            event_handler.onKeyReleased(seq, "keysequence");
        }

        if (page === "SYM" && keyToSend === " ")
            page = "ABC";
    }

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

        property real numberOfRows: pad.terminalMode ? 5 : 4
        property int maxNrOfKeys: 11            // 1 unit = panel.width / 11

        // 5 rows with the terminal strip, 4 without: recompute key height after the toggle
        onNumberOfRowsChanged: {
            if (typeof pad.calculateKeyHeight === "function")
                pad.calculateKeyHeight();
        }

        Column {
            anchors.fill: parent
            spacing: 0

            // ---------------- terminal strip
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                visible: pad.terminalMode

                ActionKey {
                    width: pad.u * 0.6
                    label: ">_"; shifted: label
                    noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                    onPressed: { Feedback.keyPressed(); pad.terminalMode = false; }
                }
                Terminal.TerminalSequenceKey { widthUnits: 10.4 / 12; label: "Esc"; sequence: "Esc" }
                Terminal.TerminalInsertKey   { widthUnits: 10.4 / 12; label: "Tab"; submitText: "\t" }
                ActionKey {
                    width: pad.u * 10.4 / 12
                    label: pad.altLatched ? "Alt•" : "Alt"; shifted: label
                    noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                    onPressed: { Feedback.keyPressed(); pad.altLatched = !pad.altLatched; }
                }
                Repeater {
                    model: [["|", "&"], ["/", "\\"], ["-", "_"], ["~", "`"], ["\"", "'"],
                            ["$", "#"], ["*", "?"], ["=", "+"], [">", "<"]]
                    Terminal.ModCharKey {
                        handler: pad; width: pad.u * 10.4 / 12
                        label: modelData[0]; shifted: modelData[0]
                        extended: [modelData[1]]; extendedShifted: [modelData[1]]
                    }
                }
            }

            Item {
                width: parent.width
                height: panel.keyHeight * 4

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
                            Terminal.ModCharKey {
                                handler: pad; width: pad.u * 1.1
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
                            Terminal.ModCharKey {
                                handler: pad; width: pad.u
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
                        ActionKey {
                            width: pad.u
                            label: pad.ctrlLatched ? "Ctrl•" : "Ctrl"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.ctrlLatched = !pad.ctrlLatched; }
                        }
                        Repeater {
                            model: pad.row3
                            Terminal.ModCharKey {
                                handler: pad; width: pad.u
                                label: modelData.l; shifted: modelData.l.toUpperCase()
                                extended: modelData.x; extendedShifted: pad.shiftedList(modelData)
                            }
                        }
                        Terminal.ModArrowKey { handler: pad; direction: "up"; width: pad.u }
                        BackspaceKey { width: pad.u }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        ActionKey {
                            width: pad.u * 1.25
                            label: "?123"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.page = "SYM"; }
                        }
                        LanguageKey { width: pad.u }
                        Terminal.ModCharKey {
                            handler: pad; width: pad.u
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
                        Terminal.ModCharKey {
                            handler: pad; width: pad.u
                            label: "."; shifted: "."
                            extended: ["?", "!", ":", ";", "-", "…"]; extendedShifted: extended
                        }
                        Terminal.ModArrowKey { handler: pad; direction: "left";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "down";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "right"; width: pad.u }
                    }
                }

                // ================= ?123 (one page, US Shift pairs on long-press)
                Column {
                    anchors.fill: parent
                    spacing: 0
                    visible: pad.page === "SYM"

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        Repeater {
                            model: [["1","!"],["2","@"],["3","#"],["4","$"],["5","%"],["6","^"],["7","&"],["8","*"],["9","("],["0",")"]]
                            Terminal.ModCharKey {
                                handler: pad; width: pad.u * 1.1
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
                            Terminal.ModCharKey {
                                handler: pad; width: pad.u
                                label: modelData[0]; shifted: modelData[0]
                                extended: [modelData[1]]; extendedShifted: [modelData[1]]
                            }
                        }
                        ReturnKey { width: pad.u * 1.5 }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        ActionKey {
                            width: pad.u
                            label: "Fn"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.page = "FN"; }
                        }
                        Repeater {
                            model: ["@", "#", "$", "%", "&", "*", "(", ")"]
                            Terminal.ModCharKey { handler: pad; width: pad.u; label: modelData; shifted: modelData }
                        }
                        Terminal.ModArrowKey { handler: pad; direction: "up"; width: pad.u }
                        BackspaceKey { width: pad.u }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        ActionKey {
                            width: pad.u * 1.25
                            label: "ABC"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.page = "ABC"; }
                        }
                        LanguageKey { width: pad.u }
                        Terminal.ModCharKey { handler: pad; width: pad.u; label: ","; shifted: ","; extended: ["<"]; extendedShifted: ["<"] }
                        // space routed through the pad so it can jump back to ABC
                        Terminal.ModCharKey {
                            handler: pad; alwaysRoute: true; width: pad.u * 3.75
                            label: "space"; shifted: label; valueToSubmit: " "; action: "space"; noMagnifier: true
                        }
                        Terminal.ModCharKey { handler: pad; width: pad.u; label: "."; shifted: "."; extended: [">"]; extendedShifted: [">"] }
                        Terminal.ModArrowKey { handler: pad; direction: "left";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "down";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "right"; width: pad.u }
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
                            // terminal: xterm escape sequences (your working approach); GUI apps: real F-key events
                            model: [["F1","\u001bOP"],["F2","\u001bOQ"],["F3","\u001bOR"],["F4","\u001bOS"],["F5","\u001b[15~"],
                                    ["F6","\u001b[17~"],["F7","\u001b[18~"],["F8","\u001b[19~"],["F9","\u001b[20~"],["F10","\u001b[21~"]]
                            Terminal.TerminalInsertKey {
                                widthUnits: 1.1; label: modelData[0]
                                submitText: pad.terminalMode ? modelData[1] : modelData[0]
                                action: pad.terminalMode ? "" : "keysequence"
                            }
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        Item { width: pad.u * 0.5; height: panel.keyHeight }
                        Terminal.TerminalInsertKey {
                            label: "F11"; submitText: pad.terminalMode ? "\u001b[23~" : "F11"; action: pad.terminalMode ? "" : "keysequence"
                        }
                        Terminal.TerminalInsertKey {
                            label: "F12"; submitText: pad.terminalMode ? "\u001b[24~" : "F12"; action: pad.terminalMode ? "" : "keysequence"
                        }
                        Terminal.TerminalSequenceKey { label: "Home"; sequence: "Home" }
                        Terminal.TerminalSequenceKey { label: "End";  sequence: "End" }
                        Terminal.TerminalSequenceKey { label: "PgUp"; sequence: "PgUp" }
                        Terminal.TerminalSequenceKey { label: "PgDn"; sequence: "PgDown" }
                        Terminal.TerminalSequenceKey { label: "Ins";  sequence: "Ins" }
                        Terminal.TerminalSequenceKey { label: "Del";  sequence: "Del" }
                        ActionKey { width: pad.u; label: "Paste"; shifted: label; action: "paste"; noMagnifier: true; skipAutoCaps: true; textCenterOffset: 0 }
                        ReturnKey { width: pad.u * 1.5 }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        ActionKey {
                            width: pad.u
                            label: "?123"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.page = "SYM"; }
                        }
                        ActionKey {
                            width: pad.u
                            label: pad.ctrlLatched ? "Ctrl•" : "Ctrl"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.ctrlLatched = !pad.ctrlLatched; }
                        }
                        ActionKey {
                            width: pad.u
                            label: pad.altLatched ? "Alt•" : "Alt"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.altLatched = !pad.altLatched; }
                        }
                        Terminal.TerminalSequenceKey { label: "Esc"; sequence: "Esc" }
                        Terminal.TerminalInsertKey   { label: "Tab"; submitText: "\t" }
                        ActionKey {
                            width: pad.u
                            label: pad.terminalMode ? ">_ on" : ">_ off"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.terminalMode = !pad.terminalMode; }
                        }
                        Terminal.TerminalInsertKey { label: "^C"; submitText: "\u0003" }
                        Terminal.TerminalInsertKey { label: "^D"; submitText: "\u0004" }
                        Terminal.TerminalInsertKey { label: "^Z"; submitText: "\u001a" }
                        Terminal.ModArrowKey { handler: pad; direction: "up"; width: pad.u }
                        BackspaceKey { width: pad.u }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 0
                        ActionKey {
                            width: pad.u * 1.25
                            label: "ABC"; shifted: label
                            noMagnifier: true; skipAutoCaps: true; overridePressArea: true; textCenterOffset: 0
                            onPressed: { Feedback.keyPressed(); pad.page = "ABC"; }
                        }
                        LanguageKey { width: pad.u }
                        Terminal.ModCharKey { handler: pad; width: pad.u; label: ","; shifted: "," }
                        SpaceKey { width: pad.u * 3.75; noMagnifier: true }
                        Terminal.ModCharKey { handler: pad; width: pad.u; label: "."; shifted: "." }
                        Terminal.ModArrowKey { handler: pad; direction: "left";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "down";  width: pad.u }
                        Terminal.ModArrowKey { handler: pad; direction: "right"; width: pad.u }
                    }
                }
            }
        }
    }
}
