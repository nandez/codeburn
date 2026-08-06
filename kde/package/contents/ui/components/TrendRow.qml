import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/format.mjs" as Format

RowLayout {
    id: row

    property string date: ""
    property real cost: 0
    property int calls: 0
    property string symbol: "$"
    property real rate: 1

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: row.date
        Layout.fillWidth: true
        elide: Text.ElideRight
    }

    PlasmaComponents.Label {
        text: Format.formatCost(row.cost, row.symbol, row.rate)
        horizontalAlignment: Text.AlignRight
    }

    PlasmaComponents.Label {
        text: Format.formatCount(row.calls) + " calls"
        opacity: 0.7
        Layout.preferredWidth: Kirigami.Units.gridUnit * 5
        horizontalAlignment: Text.AlignRight
    }
}
