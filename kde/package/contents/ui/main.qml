import QtQuick
import org.kde.plasma.plasmoid

import "lib/format.mjs" as Format

PlasmoidItem {
    id: root

    property var payload: null
    property string errorMessage: ""
    property string period: "today"
    property string insight: "activity"
    property string provider: "all"

    readonly property string panelText: {
        if (errorMessage.length > 0) return "!";
        if (payload === null) return "—";
        return Format.formatPanelCost(payload.cost * payload.currencyRate,
                                      payload.currencySymbol);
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
        onPeriodRequested: function (period) { root.setPeriod(period); }
        onInsightRequested: function (name) { root.setInsight(name); }
        onProviderRequested: function (name) { root.setProvider(name); }
    }
}
