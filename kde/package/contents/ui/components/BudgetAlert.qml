import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/format.mjs" as Format

// Mirrors gnome/indicator.js _updateBudget: a warning line above the content,
// shown only once the period's spend reaches the threshold.
RowLayout {
    id: alert

    property bool exceeded: false
    property real cost: 0
    property real threshold: 0
    property string symbol: "$"

    visible: alert.exceeded
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Icon {
        source: "dialog-warning"
        Layout.preferredWidth: Kirigami.Units.iconSizes.small
        Layout.preferredHeight: Kirigami.Units.iconSizes.small
    }

    // cost and threshold arrive already converted, so no rate is applied here.
    PlasmaComponents.Label {
        text: `Budget exceeded: ${Format.formatCost(alert.cost, alert.symbol)}`
              + ` / ${Format.formatCost(alert.threshold, alert.symbol)}`
        color: Kirigami.Theme.negativeTextColor
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
