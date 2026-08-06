import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

RowLayout {
    id: tabs

    property string current: "activity"
    signal insightSelected(string insight)

    readonly property var insights: [
        { id: "activity", label: "Activity" },
        { id: "trend",    label: "Trend"    },
        { id: "forecast", label: "Forecast" },
        { id: "pulse",    label: "Pulse"    },
        { id: "stats",    label: "Stats"    }
    ]

    Repeater {
        model: tabs.insights
        PlasmaComponents.Button {
            text: modelData.label
            checkable: true
            checked: tabs.current === modelData.id
            autoExclusive: true
            Layout.fillWidth: true
            onClicked: tabs.insightSelected(modelData.id)
        }
    }
}
