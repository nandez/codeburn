import QtQuick
import org.kde.plasma.plasmoid

import "lib/format.mjs" as Format

PlasmoidItem {
    id: root

    property var payload: null
    property string errorMessage: ""
    property string period: "today"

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
        client.fetch(newPeriod, "all");
    }

    Component.onCompleted: client.fetch(root.period, "all")

    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactRepresentation {
        panelText: root.panelText
        onToggleExpanded: root.expanded = !root.expanded
    }

    fullRepresentation: FullRepresentation {
        payload: root.payload
        errorMessage: root.errorMessage
        period: root.period
        onPeriodRequested: function (period) { root.setPeriod(period); }
    }
}
