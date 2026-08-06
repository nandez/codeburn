import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../components"
import "../lib/format.mjs" as Format
import "../lib/insights.mjs" as Insights

ColumnLayout {
    id: view

    property var payload: null
    property string symbol: "$"
    property real rate: 1

    readonly property var model: Insights.pulse(
        view.payload,
        view.payload ? view.payload.daily : [])

    function money(v) {
        return Format.formatCost(v, view.symbol, view.rate);
    }

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: "Pulse"
        font.bold: true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing

        PulseTile {
            Layout.fillWidth: true
            value: view.money(view.model.cost)
            caption: "cost"
        }
        PulseTile {
            Layout.fillWidth: true
            value: Format.formatCount(view.model.calls)
            caption: "calls"
        }
        PulseTile {
            Layout.fillWidth: true
            value: view.model.cacheHitPercent.toFixed(0) + "%"
            caption: "cache hit"
        }
    }

    PlasmaComponents.Label {
        visible: view.model.hasHistory
        text: "Last 7 days"
        font.bold: true
    }

    ColumnLayout {
        visible: view.model.hasHistory
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        KeyValueRow {
            Layout.fillWidth: true
            label: "Total spend"
            value: view.money(view.model.weekCost)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Total calls"
            value: Format.formatCount(view.model.weekCalls)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Peak day"
            value: (view.model.peakDate || "-") + "  " + view.money(view.model.peakCost)
        }
    }
}
