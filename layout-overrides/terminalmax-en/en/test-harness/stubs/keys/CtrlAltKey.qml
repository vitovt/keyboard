import QtQuick 2.4
ActionKey {
    property string modifier: "ctrl"
    readonly property bool latched: modifier === "alt" ? panel.altLatched : panel.ctrlLatched
    label: (modifier === "alt" ? "Alt" : "Ctrl") + (latched ? "•" : "")
    shifted: label
    overridePressArea: true
    onPressed: {
        if (modifier === "alt") panel.altLatched = !panel.altLatched;
        else panel.ctrlLatched = !panel.ctrlLatched;
    }
}
