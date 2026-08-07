import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/format.mjs" as Format

RowLayout {
    id: row

    property string title: ""
    property string impact: "low"
    property real savings: 0
    property string symbol: "$"
    property real rate: 1

    spacing: Kirigami.Units.smallSpacing

    // Impact is already narrowed to high/medium/low by payload.mjs, so this
    // needs no fallback branch of its own.
    readonly property color impactColor: {
        switch (row.impact) {
        case "high":   return Kirigami.Theme.negativeTextColor;
        case "medium": return Kirigami.Theme.neutralTextColor;
        default:       return Kirigami.Theme.positiveTextColor;
        }
    }

    Rectangle {
        Layout.preferredWidth: Kirigami.Units.smallSpacing
        Layout.preferredHeight: label.implicitHeight
        radius: width / 2
        color: row.impactColor
    }

    PlasmaComponents.Label {
        id: label
        text: row.title
        Layout.fillWidth: true
        elide: Text.ElideRight
    }

    PlasmaComponents.Label {
        text: Format.formatCost(row.savings, row.symbol, row.rate)
        color: row.impactColor
        font.features: ({ "tnum": 1 })
        horizontalAlignment: Text.AlignRight
    }
}
