import QtQuick
import org.kde.kirigami as Kirigami

import "../lib/format.mjs" as Format

// Kirigami's own inline message rather than a hand-rolled row: it already draws
// the rounded, semantically tinted banner with a matching border and icon, and
// tracks the theme. Mirrors gnome/indicator.js _updateBudget — shown only once
// the period's spend reaches the threshold.
Kirigami.InlineMessage {
    id: alert

    property bool exceeded: false
    property real cost: 0
    property real threshold: 0
    property string symbol: "$"

    visible: alert.exceeded
    type: Kirigami.MessageType.Error

    // cost and threshold arrive already converted, so no rate is applied here.
    text: `Budget exceeded: ${Format.formatCost(alert.cost, alert.symbol)}`
          + ` / ${Format.formatCost(alert.threshold, alert.symbol)}`
}
