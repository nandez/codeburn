import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

import "../lib/currency.mjs" as Currency

QQC2.ComboBox {
    id: picker

    property string current: "USD"
    signal currencySelected(string code)

    model: Currency.CURRENCIES
    textRole: "code"

    currentIndex: {
        for (var i = 0; i < Currency.CURRENCIES.length; i++)
            if (Currency.CURRENCIES[i].code === picker.current)
                return i;
        return 0;
    }

    onActivated: function (index) {
        picker.currencySelected(Currency.CURRENCIES[index].code);
    }
}
