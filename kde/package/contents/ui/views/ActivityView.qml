import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../components"

ColumnLayout {
    id: view

    property var payload: null
    property string symbol: "$"
    property real rate: 1

    readonly property real maxCost: {
        if (!payload || !payload.activities || payload.activities.length === 0)
            return 1;
        var m = 0;
        for (var i = 0; i < payload.activities.length; i++)
            m = Math.max(m, payload.activities[i].cost);
        return m > 0 ? m : 1;
    }

    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        // Column headers label the data rather than compete with them, so they
        // take the small utility size and the muted role.
        Item { Layout.preferredWidth: Kirigami.Units.gridUnit * 4 }
        PlasmaComponents.Label {
            text: "Name"; Layout.fillWidth: true
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        PlasmaComponents.Label {
            text: "Cost"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        PlasmaComponents.Label {
            text: "Turns"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2
            horizontalAlignment: Text.AlignRight
        }
        PlasmaComponents.Label {
            text: "1-shot"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
            horizontalAlignment: Text.AlignRight
        }
    }

    Repeater {
        model: view.payload ? view.payload.activities.slice(0, 10) : []
        ActivityRow {
            Layout.fillWidth: true
            name: modelData.name
            cost: modelData.cost
            turns: modelData.turns
            oneShotRate: modelData.oneShotRate
            maxCost: view.maxCost
            symbol: view.symbol
            rate: view.rate
        }
    }

    PlasmaComponents.Label {
        visible: view.payload !== null && view.payload.activities.length === 0
        text: "No activity in this period"
        color: Kirigami.Theme.disabledTextColor
    }

    PlasmaComponents.Label {
        visible: view.payload && view.payload.models.length > 0
        text: "Models"
        font.bold: true
    }

    Repeater {
        model: view.payload ? view.payload.models.slice(0, 3) : []
        ModelRow {
            Layout.fillWidth: true
            name: modelData.name
            cost: modelData.cost
            calls: modelData.calls
            symbol: view.symbol
            rate: view.rate
        }
    }
}
