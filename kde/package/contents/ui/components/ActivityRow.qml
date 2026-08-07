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
        // A background role, not a text one: the track is a surface behind the
        // bar, and disabledTextColor rendered it far too heavy.
        color: Kirigami.Theme.alternateBackgroundColor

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
        font.features: ({ "tnum": 1 })
    }

    PlasmaComponents.Label {
        text: row.turns
        color: Kirigami.Theme.disabledTextColor
        font.features: ({ "tnum": 1 })
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2
        horizontalAlignment: Text.AlignRight
    }

    PlasmaComponents.Label {
        text: Format.formatPercent(row.oneShotRate)
        color: Kirigami.Theme.disabledTextColor
        font.features: ({ "tnum": 1 })
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
        horizontalAlignment: Text.AlignRight
    }
}
