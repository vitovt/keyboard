/*
 * ModCharKey — character key that hands itself to the handler while Ctrl or Alt
 * is latched (same mechanism as TerminalCtrlCharKey, generalised to Alt).
 * alwaysRoute: true sends every press through the handler (used for the ?123 space key,
 * so the pad can jump back to ABC after a space).
 */

import QtQuick 2.4

import MaliitKeyboard 2.0

import keys 1.0

CharKey {
    property var handler
    property bool alwaysRoute: false

    allowPreeditHandler: handler ? (alwaysRoute || handler.anyModifier) : false
    preeditHandler: handler
}
