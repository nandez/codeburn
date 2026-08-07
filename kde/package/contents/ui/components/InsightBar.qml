import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "../lib/views.mjs" as Views

// The popup is far too narrow for six tabs — they rendered as "Acti… Tre…
// Forec…" — so the bar names the view you are on and hands switching off to a
// menu. It doubles as each view's header, which is why the views themselves no
// longer draw their own bold title.
RowLayout {
    id: bar

    property string current: "activity"
    property bool showFindings: false
    signal insightSelected(string insight)

    readonly property var views: Views.insights(bar.showFindings)

    // Falls back to the first view when `current` names one that is not in the
    // list, which is the state right after the findings setting is turned off.
    readonly property var activeView: {
        for (var i = 0; i < bar.views.length; i++)
            if (bar.views[i].id === bar.current)
                return bar.views[i];
        return bar.views[0];
    }

    spacing: Kirigami.Units.smallSpacing

    Kirigami.Icon {
        source: bar.activeView.icon
        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
    }

    PlasmaComponents.Label {
        text: bar.activeView.label
        font.bold: true
        Layout.fillWidth: true
        elide: Text.ElideRight
    }

    PlasmaComponents.ToolButton {
        id: switcher

        icon.name: "overflow-menu"
        display: QQC2.AbstractButton.IconOnly
        checked: viewMenu.visible

        QQC2.ToolTip.text: "Change view"
        QQC2.ToolTip.visible: switcher.hovered
        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

        onClicked: viewMenu.popup(switcher, 0, switcher.height)
    }

    // PlasmaComponents rather than QQC2 so the menu is themed like the rest of
    // the popup and behaves inside it.
    PlasmaComponents.Menu {
        id: viewMenu

        // Instantiator rather than Repeater: Menu takes its children through
        // insertItem, and the list length changes when findings are toggled.
        Instantiator {
            model: bar.views

            onObjectAdded: function (index, object) { viewMenu.insertItem(index, object); }
            onObjectRemoved: function (index, object) { viewMenu.removeItem(object); }

            delegate: PlasmaComponents.MenuItem {
                text: modelData.label
                icon.name: modelData.icon
                checkable: true
                checked: bar.current === modelData.id
                onTriggered: bar.insightSelected(modelData.id)
            }
        }
    }
}
