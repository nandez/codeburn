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

    readonly property var model: Insights.stats(
        view.payload,
        view.payload ? view.payload.daily : [])

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: "Stats"
        font.bold: true
    }

    KeyValueRow {
        Layout.fillWidth: true
        label: "Favorite model"
        value: view.model.favoriteModel
    }
    KeyValueRow {
        Layout.fillWidth: true
        label: "Active days"
        value: String(view.model.activeDays)
    }
    KeyValueRow {
        Layout.fillWidth: true
        label: "Current streak"
        value: view.model.streak + " days"
    }
    KeyValueRow {
        Layout.fillWidth: true
        visible: view.model.peakDate !== null
        label: "Peak day"
        value: view.model.peakDate + "  "
               + Format.formatCost(view.model.peakCost, view.symbol, view.rate)
    }
}
