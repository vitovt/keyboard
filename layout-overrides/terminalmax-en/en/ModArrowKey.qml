/*
 * ModArrowKey — ArrowKey with optional modifier routing.
 * When handler.anyModifier is true the key calls handler.onKeyReleased
 * instead of the default event_handler, so Ctrl/Alt + arrow can be
 * handled by the layout (e.g. word-jump in EnPad).
 * Falls back to plain ArrowKey behaviour when handler is null.
 */

import QtQuick 2.4
import keys 1.0

ArrowKey {
    property var handler: null
    allowPreeditHandler: handler !== null && handler.anyModifier
    preeditHandler: handler
}
