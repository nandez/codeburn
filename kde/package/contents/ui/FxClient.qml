import QtQuick

import "lib/currency.mjs" as Currency

QtObject {
    id: root

    signal rateReady(string code, real rate)

    // Rates are cached for the session; frankfurter publishes daily.
    property var _cache: ({ "USD": 1 })

    function fetchRate(code) {
        if (root._cache[code] !== undefined) {
            root.rateReady(code, root._cache[code]);
            return;
        }

        var url = Currency.fxUrl(code);
        if (url === null) {
            root.rateReady(code, 1);
            return;
        }

        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            if (xhr.status !== 200)
                return; // leave the previous rate in place
            var rate = Currency.parseFxResponse(xhr.responseText, code);
            if (rate === null)
                return;
            root._cache[code] = rate;
            root.rateReady(code, rate);
        };
        xhr.open("GET", url);
        xhr.send();
    }
}
