import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents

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

        onLoaded: function (data) {
            root.errorMessage = "";
            root.payload = data;
        }
        onFailed: function (message) {
            root.errorMessage = message;
        }
    }

    Component.onCompleted: client.fetch(root.period, "all")

    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactRepresentation {
        panelText: root.panelText
        onToggleExpanded: root.expanded = !root.expanded
    }

    fullRepresentation: PlasmaComponents.Label {
        text: root.errorMessage.length > 0
              ? root.errorMessage
              : (root.payload ? root.payload.label : "Loading…")
    }
}
