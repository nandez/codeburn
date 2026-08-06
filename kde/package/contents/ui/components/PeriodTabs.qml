import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

RowLayout {
    id: tabs

    property string current: "today"
    signal periodSelected(string period)

    readonly property var periods: [
        { id: "today",  label: "Today" },
        { id: "week",   label: "Week"  },
        { id: "30days", label: "30d"   },
        { id: "month",  label: "Month" }
    ]

    Repeater {
        model: tabs.periods
        PlasmaComponents.Button {
            text: modelData.label
            checkable: true
            checked: tabs.current === modelData.id
            autoExclusive: true
            Layout.fillWidth: true
            onClicked: tabs.periodSelected(modelData.id)
        }
    }
}
