import QtQuick
import org.kde.plasma.plasmoid

import "lib/format.mjs" as Format
import "lib/currency.mjs" as Currency

PlasmoidItem {
    id: root

    property var payload: null
    property string errorMessage: ""
    property string period: "today"
    property string insight: "activity"
    property string provider: "all"

    property string currencyCode: "USD"
    property real fxRate: 1
    readonly property string currencySymbol: Currency.findCurrency(root.currencyCode).symbol

    readonly property string panelText: {
        if (errorMessage.length > 0) return "!";
        if (payload === null) return "—";
        return Format.formatPanelCost(payload.cost * root.fxRate, root.currencySymbol);
    }

    FxClient {
        id: fx
        onRateReady: function (code, rate) {
            if (code === root.currencyCode)
                root.fxRate = rate;
        }
    }

    function setCurrency(code) {
        root.currencyCode = code;
        root.fxRate = 1;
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
        currencyCode: root.currencyCode
        currencySymbol: root.currencySymbol
        fxRate: root.fxRate
        onPeriodRequested: function (period) { root.setPeriod(period); }
        onInsightRequested: function (name) { root.setInsight(name); }
        onProviderRequested: function (name) { root.setProvider(name); }
        onCurrencyRequested: function (code) { root.setCurrency(code); }
    }
}
