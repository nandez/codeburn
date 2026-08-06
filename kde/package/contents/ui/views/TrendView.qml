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

    // Last seven days, most recent first — mirrors _renderTrendView's
    // slice(-7).reverse().
    readonly property var rows: {
        if (!payload || !payload.daily) return [];
        var last = payload.daily.slice(-7);
        var out = [];
        for (var i = last.length - 1; i >= 0; i--) out.push(last[i]);
        return out;
    }

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: "Trend"
        font.bold: true
    }

    PlasmaComponents.Label {
        visible: view.rows.length === 0
        text: "Not enough history yet"
        opacity: 0.7
    }

    Repeater {
        model: view.rows
        TrendRow {
            Layout.fillWidth: true
            date: modelData.date
            cost: modelData.cost
            calls: modelData.calls
            symbol: view.symbol
            rate: view.rate
        }
    }
}
