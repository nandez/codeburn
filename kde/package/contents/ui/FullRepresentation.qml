import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "components"
import "views"
import "lib/format.mjs" as Format
import "lib/views.mjs" as Views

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
    property bool fxBusy: false
    signal currencyRequested(string code)
    property bool showFindings: false
    property var budget: null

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

    // BudgetAlert derives its own visibility from `exceeded`, so the error case
    // is folded in here rather than overriding `visible` from outside.
    BudgetAlert {
        Layout.fillWidth: true
        exceeded: full.errorMessage.length === 0
                  && full.budget !== null && full.budget.exceeded
        cost: full.budget ? full.budget.cost : 0
        threshold: full.budget ? full.budget.threshold : 0
        symbol: full.currencySymbol
    }

    ColumnLayout {
        visible: full.errorMessage.length === 0
        Layout.fillWidth: true
        spacing: 0

        // The currency picker shares the hero row rather than owning a row of
        // its own at the bottom of the popup.
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.Label {
                text: full.payload
                      ? Format.formatCost(full.payload.cost, full.currencySymbol, full.fxRate)
                      : "—"
                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 10
                font.bold: true
                // Tabular figures: the total refreshes on a timer, and
                // proportional digits make it twitch as the width changes.
                font.features: ({ "tnum": 1 })
                color: Kirigami.Theme.highlightColor
                Layout.fillWidth: true
                elide: Text.ElideRight
                // Still the previous currency's real figure, dimmed to show it
                // is about to be restated rather than that it is wrong.
                opacity: full.fxBusy ? 0.4 : 1
            }

            PlasmaComponents.BusyIndicator {
                visible: full.fxBusy
                running: full.fxBusy
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }

            CurrencyPicker {
                Layout.alignment: Qt.AlignTop
                current: full.currencyCode
                onCurrencySelected: function (code) { full.currencyRequested(code); }
            }
        }

        PlasmaComponents.Label {
            text: full.payload
                  ? `${full.payload.label} · ${full.payload.calls} calls · ${full.payload.sessions} sessions`
                  : "Loading…"
            color: Kirigami.Theme.disabledTextColor
        }
    }

    SpendChart {
        Layout.fillWidth: true
        payload: full.payload
        symbol: full.currencySymbol
        rate: full.fxRate
    }

    // Provider and period share one row of dropdowns, replacing two full-width
    // rows of buttons and leaving the whole width to the insight bar.
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        FilterSelect {
            Layout.fillWidth: true
            options: Views.PROVIDERS
            current: full.provider
            onOptionSelected: function (id) { full.providerRequested(id); }
        }

        FilterSelect {
            Layout.fillWidth: true
            options: Views.PERIODS
            current: full.period
            onOptionSelected: function (id) { full.periodRequested(id); }
        }
    }

    InsightBar {
        Layout.fillWidth: true
        current: full.insight
        showFindings: full.showFindings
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
            case "findings": return full.showFindings ? findingsComponent : activityComponent;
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

    Component {
        id: findingsComponent
        FindingsView {
            payload: full.payload
            symbol: full.currencySymbol
            rate: full.fxRate
        }
    }

    Item { Layout.fillHeight: true }
}
