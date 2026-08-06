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
                  ? Format.formatCost(full.payload.cost, full.payload.currencySymbol,
                                      full.payload.currencyRate)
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

    PeriodTabs {
        Layout.fillWidth: true
        current: full.period
        onPeriodSelected: function (period) { full.periodRequested(period); }
    }

    ActivityView {
        Layout.fillWidth: true
        payload: full.payload
    }

    Item { Layout.fillHeight: true }
}
