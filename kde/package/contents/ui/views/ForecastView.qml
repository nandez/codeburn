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

    readonly property var model: payload
        ? Insights.forecast(payload.daily, new Date())
        : Insights.forecast([], new Date())

    function money(v) {
        return Format.formatCost(v, view.symbol, view.rate);
    }

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: "Forecast"
        font.bold: true
    }

    PlasmaComponents.Label {
        visible: !view.model.ready
        text: "Need at least 3 days of history"
        opacity: 0.7
    }

    ColumnLayout {
        visible: view.model.ready
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        KeyValueRow {
            Layout.fillWidth: true
            label: "7-day avg"
            value: view.money(view.model.sevenDayAvg)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Yesterday"
            value: view.money(view.model.yesterday)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Day-over-day"
            value: Format.formatSignedPercent(view.model.dayOverDayPercent)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Month projection"
            value: view.money(view.model.monthProjection)
        }
        KeyValueRow {
            Layout.fillWidth: true
            label: "Days elapsed"
            value: view.model.dayOfMonth + " of " + view.model.daysInMonth
        }
    }
}
