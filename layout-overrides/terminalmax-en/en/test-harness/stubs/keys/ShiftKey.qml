import QtQuick 2.4
ActionKey { label: "⇧"; shifted: "⇧"; overridePressArea: true; onPressed: panel.activeKeypadState = panel.activeKeypadState === "NORMAL" ? "SHIFTED" : "NORMAL" }
