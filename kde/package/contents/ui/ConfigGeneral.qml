import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_codeburnPath: pathField.text
    property alias cfg_refreshIntervalSeconds: intervalSpin.value
    property alias cfg_showFindings: findingsCheck.checked
    property alias cfg_budgetAlertEnabled: budgetCheck.checked
    property alias cfg_budgetThreshold: thresholdField.realValue

    QQC2.TextField {
        id: pathField
        Kirigami.FormData.label: "CodeBurn executable:"
        placeholderText: "Leave empty to resolve from PATH"
        Layout.fillWidth: true
    }

    QQC2.Label {
        text: "Set this if the widget shows \"!\" — plasmashell does not inherit your shell's PATH."
        wrapMode: Text.Wrap
        color: Kirigami.Theme.disabledTextColor
        Layout.maximumWidth: Kirigami.Units.gridUnit * 20
    }

    QQC2.SpinBox {
        id: intervalSpin
        Kirigami.FormData.label: "Refresh every (seconds):"
        from: 30
        to: 3600
        stepSize: 30
    }

    Item { Kirigami.FormData.isSection: true }

    QQC2.CheckBox {
        id: findingsCheck
        Kirigami.FormData.label: "Optimize findings:"
        text: "Show the Findings tab"
    }

    QQC2.Label {
        text: "Collecting findings runs the optimize pass on every refresh, which "
              + "is measurably slower on a long history. Left off, the CLI is "
              + "called with --no-optimize and the tab is hidden."
        wrapMode: Text.Wrap
        color: Kirigami.Theme.disabledTextColor
        Layout.maximumWidth: Kirigami.Units.gridUnit * 20
    }

    Item { Kirigami.FormData.isSection: true }

    QQC2.CheckBox {
        id: budgetCheck
        Kirigami.FormData.label: "Budget alert:"
        text: "Warn when spend reaches a threshold"
    }

    // Deliberately a TextField rather than a SpinBox. org.kde.desktop's
    // SpinBox re-runs valueFromText on every keystroke (see its onTextEdited,
    // working around QTBUG-91281) and hardcodes an IntValidator, so a
    // cents-backed decimal SpinBox rewrites the text mid-word: typing "12"
    // lands as 1.20. A field that commits on editingFinished has no such race.
    QQC2.TextField {
        id: thresholdField
        Kirigami.FormData.label: "Threshold (USD):"
        enabled: budgetCheck.checked
        placeholderText: "0.00"
        inputMethodHints: Qt.ImhFormattedNumbersOnly
        Layout.maximumWidth: Kirigami.Units.gridUnit * 8

        // KConfigXT holds the setting as a Double in USD; the text is only the
        // editable surface, and this is what the cfg_ alias reads and writes.
        property real realValue: 0

        // Pinned to the C locale so the separator the validator accepts is the
        // same one toFixed() writes back. Without this, a comma-decimal locale
        // rejects the field's own formatted output as unacceptable input.
        validator: DoubleValidator {
            locale: "C"
            bottom: 0
            top: 1000000
            decimals: 2
            notation: DoubleValidator.StandardNotation
        }

        function commit() {
            var n = parseFloat(String(thresholdField.text).replace(",", "."));
            thresholdField.realValue = (isNaN(n) || n < 0) ? 0 : n;
            thresholdField.text = thresholdField.realValue.toFixed(2);
        }

        onEditingFinished: thresholdField.commit()

        // Reformat when the value arrives from the config, but never while the
        // user is mid-edit — that is exactly the SpinBox bug being avoided.
        onRealValueChanged: if (!thresholdField.activeFocus)
            thresholdField.text = thresholdField.realValue.toFixed(2);

        Component.onCompleted: thresholdField.text = thresholdField.realValue.toFixed(2)
    }

    QQC2.Label {
        text: "Compared against the selected period's total. The threshold is "
              + "held in USD, so switching display currency never changes "
              + "whether the alert fires."
        wrapMode: Text.Wrap
        color: Kirigami.Theme.disabledTextColor
        Layout.maximumWidth: Kirigami.Units.gridUnit * 20
    }
}
