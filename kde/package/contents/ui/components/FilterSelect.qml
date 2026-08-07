import QtQuick
import QtQuick.Controls as QQC2

// A dropdown over a { id, label } list. Shaped like CurrencyPicker so the two
// read the same; used for both the provider and the period filter.
QQC2.ComboBox {
    id: select

    property var options: []
    property string current: ""
    signal optionSelected(string id)

    model: select.options
    textRole: "label"

    currentIndex: {
        for (var i = 0; i < select.options.length; i++)
            if (select.options[i].id === select.current)
                return i;
        return 0;
    }

    onActivated: function (index) {
        select.optionSelected(select.options[index].id);
    }
}
