import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

RowLayout {
    id: row

    property string label: ""
    property string value: ""

    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents.Label {
        text: row.label
        Layout.fillWidth: true
        elide: Text.ElideRight
        opacity: 0.8
    }

    PlasmaComponents.Label {
        text: row.value
        horizontalAlignment: Text.AlignRight
    }
}
