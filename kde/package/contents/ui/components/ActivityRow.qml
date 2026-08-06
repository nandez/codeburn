import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/format.mjs" as Format

RowLayout {
    id: row

    property string name: ""
    property real cost: 0
    property int turns: 0
    property var oneShotRate: null
    property real maxCost: 1
    property string symbol: "$"
    property real rate: 1

    spacing: Kirigami.Units.smallSpacing

    Rectangle {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 4
        Layout.preferredHeight: Kirigami.Units.smallSpacing * 2
        radius: height / 2
        color: Kirigami.Theme.disabledTextColor

        Rectangle {
            width: parent.width * Math.min(1, row.maxCost > 0 ? row.cost / row.maxCost : 0)
            height: parent.height
            radius: parent.radius
            color: Kirigami.Theme.highlightColor
        }
    }

    PlasmaComponents.Label {
        text: row.name
        Layout.fillWidth: true
        elide: Text.ElideRight
    }

    PlasmaComponents.Label {
        text: Format.formatCost(row.cost, row.symbol, row.rate)
    }

    PlasmaComponents.Label {
        text: row.turns
        opacity: 0.7
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2
        horizontalAlignment: Text.AlignRight
    }

    PlasmaComponents.Label {
        text: Format.formatPercent(row.oneShotRate)
        opacity: 0.7
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
        horizontalAlignment: Text.AlignRight
    }
}
