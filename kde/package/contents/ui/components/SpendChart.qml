import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/chart.mjs" as Chart
import "../lib/format.mjs" as Format

ColumnLayout {
    id: chart

    property var payload: null
    property string symbol: "$"
    property real rate: 1

    readonly property int barHeight: Kirigami.Units.gridUnit * 3
    readonly property var model: Chart.chartColumns(
        chart.payload ? chart.payload.daily : [], chart.barHeight)

    // -1 means "no column hovered"; the label falls back to the totals.
    property int hoveredIndex: -1

    visible: model.visible
    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        Layout.fillWidth: true
        color: Kirigami.Theme.disabledTextColor
        font.features: ({ "tnum": 1 })
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        text: {
            if (chart.hoveredIndex < 0 || chart.hoveredIndex >= chart.model.columns.length)
                return "In: " + Format.formatTokensCompact(chart.model.totalIn)
                     + "  Out: " + Format.formatTokensCompact(chart.model.totalOut);
            var c = chart.model.columns[chart.hoveredIndex];
            return c.date + "  "
                 + Format.formatTokensCompact(c.inputTokens) + "/"
                 + Format.formatTokensCompact(c.outputTokens) + "  "
                 + Format.formatCost(c.cost, chart.symbol, chart.rate);
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: chart.barHeight
        spacing: 2

        Repeater {
            model: chart.model.columns

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(2, parent.height * modelData.fraction)
                    radius: 2
                    color: hover.hovered
                           ? Kirigami.Theme.textColor
                           : Kirigami.Theme.highlightColor
                }

                HoverHandler {
                    id: hover
                    // Only clear if THIS bar is the one currently showing. Moving
                    // the pointer straight from one bar to the next fires the new
                    // bar's enter and the old bar's leave in unspecified order; an
                    // unconditional clear would blank the label mid-sweep.
                    onHoveredChanged: {
                        if (hovered)
                            chart.hoveredIndex = index;
                        else if (chart.hoveredIndex === index)
                            chart.hoveredIndex = -1;
                    }
                }
            }
        }
    }
}
