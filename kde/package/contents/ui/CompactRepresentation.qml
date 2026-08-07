import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

MouseArea {
    id: compactRoot

    // Driven by main.qml rather than reaching back through the plasmoid
    // object: `plasmoid.rootItem` is a Plasma 5-ism that resolves to undefined
    // here, and no Plasma 6 applet on the system uses it. KDE's own kdeconnect
    // applet passes the state it needs into the representation the same way.
    property string panelText: ""
    signal toggleExpanded()

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    // Size to the widest string the panel can ever show, not to the current
    // one. Without this the panel visibly jumps every refresh as the cost
    // changes width. Technique from develop.kde.org's "Avoid Widget Resize on
    // Text Change" example.
    TextMetrics {
        id: widest
        font: label.font
        text: "$8888.88"
    }

    Layout.minimumWidth: vertical
        ? 0
        : flame.implicitWidth + content.columnSpacing + widest.width
          + Kirigami.Units.smallSpacing * 2
    Layout.minimumHeight: vertical
        ? content.implicitHeight + Kirigami.Units.smallSpacing * 2
        : 0

    onClicked: compactRoot.toggleExpanded()

    // Side by side on a horizontal panel, stacked on a vertical one, which is
    // the only arrangement that fits a panel a few gridUnits wide.
    GridLayout {
        id: content

        anchors.centerIn: parent
        columns: compactRoot.vertical ? 1 : 2
        rowSpacing: 0
        columnSpacing: Kirigami.Units.smallSpacing

        // Mirrors gnome/indicator.js _buildPanelButton, which draws the flame
        // as an emoji in a label. The codeburn-symbolic.svg that GNOME ships
        // alongside it is never referenced by any of its code.
        PlasmaComponents.Label {
            id: flame
            text: "🔥"
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        }

        // Deliberately NOT width-pinned. Reserving the widest string here and
        // centring inside it left "$136" floating in a box sized for
        // "$8888.88", which reads as a gap after the flame. The reserve now
        // lives on the applet's Layout.minimumWidth instead: the panel slot
        // still never resizes, and the flame and amount stay adjacent.
        PlasmaComponents.Label {
            id: label
            text: compactRoot.panelText
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            horizontalAlignment: Text.AlignHCenter
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        }
    }
}
