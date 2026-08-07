import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../components"
import "../lib/format.mjs" as Format

ColumnLayout {
    id: view

    property var payload: null
    property string symbol: "$"
    property real rate: 1

    readonly property var findings: payload ? payload.findings : []

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        visible: view.payload !== null && view.payload.findingCount > 0
        text: `${Format.formatCount(view.payload ? view.payload.findingCount : 0)} findings`
              + ` · save ~${Format.formatCost(view.payload ? view.payload.findingSavings : 0, view.symbol, view.rate)}`
        color: Kirigami.Theme.disabledTextColor
    }

    Repeater {
        model: view.findings.slice(0, 10)
        FindingRow {
            Layout.fillWidth: true
            title: modelData.title
            impact: modelData.impact
            savings: modelData.savings
            symbol: view.symbol
            rate: view.rate
        }
    }

    // findingCount counts every finding; topFindings is capped at 10 by the
    // CLI, so say so rather than letting the totals look inconsistent.
    PlasmaComponents.Label {
        visible: view.payload !== null
                 && view.payload.findingCount > view.findings.length
        text: `+${view.payload ? view.payload.findingCount - view.findings.length : 0} more`
        color: Kirigami.Theme.disabledTextColor
    }

    PlasmaComponents.Label {
        visible: view.payload !== null && view.payload.findingCount === 0
        text: "No optimize findings in this period"
        color: Kirigami.Theme.disabledTextColor
    }

    PlasmaComponents.Label {
        visible: view.payload !== null && view.payload.findingCount > 0
        text: "Run `codeburn optimize` to act on these"
        color: Kirigami.Theme.disabledTextColor
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
