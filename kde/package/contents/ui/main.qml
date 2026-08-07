import QtQuick
import org.kde.plasma.plasmoid

import "lib/format.mjs" as Format
import "lib/currency.mjs" as Currency
import "lib/budget.mjs" as Budget

PlasmoidItem {
    id: root

    property var payload: null
    property string errorMessage: ""
    property string period: "today"
    property string insight: "activity"
    property string provider: "all"

    // currencyCode/fxRate are the committed pair that everything displayed is
    // converted with. They only ever change together, when a rate arrives —
    // adopting the new symbol before its rate briefly rendered USD magnitudes
    // under, say, a euro sign.
    property string currencyCode: "USD"
    property real fxRate: 1
    readonly property string currencySymbol: Currency.findCurrency(root.currencyCode).symbol

    property string pendingCurrency: ""
    readonly property bool fxBusy: root.pendingCurrency.length > 0

    // The picker follows the click immediately even though the amounts below it
    // stay in the old currency until the rate lands.
    readonly property string selectedCurrency: root.fxBusy ? root.pendingCurrency
                                                           : root.currencyCode

    readonly property var budget: Budget.budgetStatus(
        Plasmoid.configuration.budgetAlertEnabled,
        Plasmoid.configuration.budgetThreshold,
        root.payload ? root.payload.cost : 0,
        root.fxRate)

    readonly property string panelText: {
        if (errorMessage.length > 0) return "!";
        if (payload === null) return "—";
        return Format.formatPanelCost(payload.cost * root.fxRate, root.currencySymbol);
    }

    FxClient {
        id: fx

        onRateReady: function (code, rate) {
            if (code !== root.pendingCurrency)
                return;
            root.currencyCode = code;
            root.fxRate = rate;
            root.pendingCurrency = "";
        }

        // Keep the currency that is already on screen. Its rate is still
        // correct, so the popup stays truthful rather than falling back to 1.
        onRateFailed: function (code) {
            if (code === root.pendingCurrency)
                root.pendingCurrency = "";
        }
    }

    function setCurrency(code) {
        if (code === root.currencyCode && !root.fxBusy)
            return;
        root.pendingCurrency = code;
        fx.fetchRate(code);
    }

    // The user's own choice wins for the rest of the session; until they make
    // one, follow whatever currency the CLI already applied. Seeding from the
    // payload is why this port needs no config-file reading.
    property bool _currencySeeded: false

    onPayloadChanged: {
        if (root._currencySeeded || root.payload === null)
            return;
        root._currencySeeded = true;
        if (root.payload.currencyCode !== "USD")
            root.setCurrency(root.payload.currencyCode);
    }

    CodeBurnClient {
        id: client
        codeburnPath: Plasmoid.configuration.codeburnPath
        includeOptimize: Plasmoid.configuration.showFindings

        onLoaded: function (data) {
            root.errorMessage = "";
            root.payload = data;
        }
        onFailed: function (message) {
            root.errorMessage = message;
        }
    }

    function setPeriod(newPeriod) {
        if (newPeriod === root.period)
            return;
        root.period = newPeriod;
        root.payload = null;
        client.fetch(newPeriod, root.provider);
    }

    function setInsight(name) {
        root.insight = name;
    }

    // Toggling the setting changes the CLI arguments, so the current payload
    // carries the wrong optimize block either way: with it off the findings are
    // stale, with it on they were never fetched. Refetch, and step off the
    // Findings tab if it just disappeared.
    Connections {
        target: Plasmoid.configuration
        function onShowFindingsChanged() {
            if (!Plasmoid.configuration.showFindings && root.insight === "findings")
                root.insight = "activity";
            root.payload = null;
            client.fetch(root.period, root.provider);
        }
    }

    function setProvider(name) {
        if (name === root.provider)
            return;
        root.provider = name;
        root.payload = null;
        client.fetch(root.period, name);
    }

    Component.onCompleted: client.fetch(root.period, root.provider)

    // Honours the refreshIntervalSeconds setting. Clamped to the same 30s floor
    // the config page enforces, so a hand-edited config file cannot turn this
    // into a hot loop spawning a CLI process. Restarts on an interval change.
    Timer {
        running: true
        repeat: true
        interval: Math.max(30, Plasmoid.configuration.refreshIntervalSeconds) * 1000
        onTriggered: {
            if (!client.busy)
                client.fetch(root.period, root.provider);
        }
    }

    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactRepresentation {
        panelText: root.panelText
        onToggleExpanded: root.expanded = !root.expanded
    }

    fullRepresentation: FullRepresentation {
        payload: root.payload
        errorMessage: root.errorMessage
        period: root.period
        insight: root.insight
        provider: root.provider
        currencyCode: root.selectedCurrency
        currencySymbol: root.currencySymbol
        fxRate: root.fxRate
        fxBusy: root.fxBusy
        showFindings: Plasmoid.configuration.showFindings
        budget: root.budget
        onPeriodRequested: function (period) { root.setPeriod(period); }
        onInsightRequested: function (name) { root.setInsight(name); }
        onProviderRequested: function (name) { root.setProvider(name); }
        onCurrencyRequested: function (code) { root.setCurrency(code); }
    }
}
