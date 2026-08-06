import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: tile

    property string value: ""
    property string caption: ""

    spacing: 0

    PlasmaComponents.Label {
        text: tile.value
        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 3
        Layout.alignment: Qt.AlignHCenter
    }

    PlasmaComponents.Label {
        text: tile.caption
        opacity: 0.7
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        Layout.alignment: Qt.AlignHCenter
    }
}
