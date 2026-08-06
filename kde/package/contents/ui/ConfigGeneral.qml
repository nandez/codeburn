import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_codeburnPath: pathField.text
    property alias cfg_refreshIntervalSeconds: intervalSpin.value

    QQC2.TextField {
        id: pathField
        Kirigami.FormData.label: "CodeBurn executable:"
        placeholderText: "Leave empty to resolve from PATH"
        Layout.fillWidth: true
    }

    QQC2.Label {
        text: "Set this if the widget shows \"!\" — plasmashell does not inherit your shell's PATH."
        wrapMode: Text.Wrap
        opacity: 0.7
        Layout.maximumWidth: Kirigami.Units.gridUnit * 20
    }

    QQC2.SpinBox {
        id: intervalSpin
        Kirigami.FormData.label: "Refresh every (seconds):"
        from: 30
        to: 3600
        stepSize: 30
    }
}
