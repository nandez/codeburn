import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

// A stat sits on its own card ground so the three tiles read as a group rather
// than as three loose stacks of text.
Rectangle {
    id: tile

    property string value: ""
    property string caption: ""

    color: Kirigami.Theme.alternateBackgroundColor
    radius: Kirigami.Units.cornerRadius

    implicitWidth: content.implicitWidth + Kirigami.Units.largeSpacing
    implicitHeight: content.implicitHeight + Kirigami.Units.largeSpacing

    ColumnLayout {
        id: content

        anchors.centerIn: parent
        spacing: 0

        PlasmaComponents.Label {
            text: tile.value
            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 3
            // Tabular figures so the number does not jitter as it refreshes.
            font.features: ({ "tnum": 1 })
            Layout.alignment: Qt.AlignHCenter
        }

        PlasmaComponents.Label {
            text: tile.caption
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
