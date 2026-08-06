import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

RowLayout {
    id: tabs

    property string current: "today"
    signal periodSelected(string period)

    readonly property var periods: [
        { id: "today",  label: "Today"   },
        { id: "week",   label: "7 Days"  },
        { id: "30days", label: "30 Days" },
        { id: "month",  label: "Month"   },
        { id: "all",    label: "6 Months"}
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
