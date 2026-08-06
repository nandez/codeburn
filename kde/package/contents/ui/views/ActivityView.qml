import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../components"

ColumnLayout {
    id: view

    property var payload: null

    readonly property real maxCost: {
        if (!payload || !payload.activities || payload.activities.length === 0)
            return 1;
        var m = 0;
        for (var i = 0; i < payload.activities.length; i++)
            m = Math.max(m, payload.activities[i].cost);
        return m > 0 ? m : 1;
    }

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: "Activity"
        font.bold: true
    }

    Repeater {
        model: view.payload ? view.payload.activities : []
        ActivityRow {
            Layout.fillWidth: true
            name: modelData.name
            cost: modelData.cost
            turns: modelData.turns
            maxCost: view.maxCost
            symbol: view.payload.currencySymbol
            rate: view.payload.currencyRate
        }
    }

    PlasmaComponents.Label {
        visible: view.payload !== null && view.payload.activities.length === 0
        text: "No activity in this period"
        opacity: 0.7
    }
}
