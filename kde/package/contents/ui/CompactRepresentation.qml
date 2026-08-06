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

    Layout.minimumWidth: vertical ? 0 : widest.width + Kirigami.Units.smallSpacing * 2
    Layout.minimumHeight: vertical ? label.implicitHeight + Kirigami.Units.smallSpacing * 2 : 0

    onClicked: compactRoot.toggleExpanded()

    PlasmaComponents.Label {
        id: label
        anchors.centerIn: parent
        text: compactRoot.panelText
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        horizontalAlignment: Text.AlignHCenter
    }
}
