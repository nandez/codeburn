import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "components"
import "views"
import "lib/format.mjs" as Format

ColumnLayout {
    id: full

    // State is pushed in from main.qml; see the note in CompactRepresentation.
    property var payload: null
    property string errorMessage: ""
    property string period: "today"
    signal periodRequested(string period)
    property string insight: "activity"
    signal insightRequested(string insight)
    property string provider: "all"
    signal providerRequested(string provider)
    property string currencyCode: "USD"
    property string currencySymbol: "$"
    property real fxRate: 1
    signal currencyRequested(string code)

    Layout.minimumWidth: Kirigami.Units.gridUnit * 18
    Layout.minimumHeight: Kirigami.Units.gridUnit * 20
    spacing: Kirigami.Units.largeSpacing

    PlasmaComponents.Label {
        text: "CodeBurn"
        font.bold: true
        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
    }

    PlasmaComponents.Label {
        visible: full.errorMessage.length > 0
        text: full.errorMessage
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    ColumnLayout {
        visible: full.errorMessage.length === 0
        Layout.fillWidth: true
        spacing: 0

        PlasmaComponents.Label {
            text: full.payload
                  ? Format.formatCost(full.payload.cost, full.currencySymbol, full.fxRate)
                  : "—"
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 10
        }

        PlasmaComponents.Label {
            text: full.payload
                  ? `${full.payload.label} · ${full.payload.calls} calls · ${full.payload.sessions} sessions`
                  : "Loading…"
            opacity: 0.7
        }
    }

    SpendChart {
        Layout.fillWidth: true
        payload: full.payload
        symbol: full.currencySymbol
        rate: full.fxRate
    }

    ProviderTabs {
        Layout.fillWidth: true
        current: full.provider
        onProviderSelected: function (name) { full.providerRequested(name); }
    }

    PeriodTabs {
        Layout.fillWidth: true
        current: full.period
        onPeriodSelected: function (period) { full.periodRequested(period); }
    }

    InsightTabs {
        Layout.fillWidth: true
        current: full.insight
        onInsightSelected: function (name) { full.insightRequested(name); }
    }

    Loader {
        Layout.fillWidth: true
        sourceComponent: {
            switch (full.insight) {
            case "trend":    return trendComponent;
            case "forecast": return forecastComponent;
            case "pulse":    return pulseComponent;
            case "stats":    return statsComponent;
            default:         return activityComponent;
            }
        }
    }

    Component {
        id: activityComponent
        ActivityView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    Component {
        id: trendComponent
        TrendView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    Component {
        id: forecastComponent
        ForecastView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    Component {
        id: pulseComponent
        PulseView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    Component {
        id: statsComponent
        StatsView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        CurrencyPicker {
            current: full.currencyCode
            onCurrencySelected: function (code) { full.currencyRequested(code); }
        }

        Item { Layout.fillWidth: true }
    }

    Item { Layout.fillHeight: true }
}
