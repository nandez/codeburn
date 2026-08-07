import QtQuick

import "lib/currency.mjs" as Currency

QtObject {
    id: root

    signal rateReady(string code, real rate)
    // Callers gate UI on a fetch being in flight, so every failure path has to
    // report back — otherwise a dead network leaves the popup waiting forever.
    signal rateFailed(string code)

    // Rates are cached for the session; frankfurter publishes daily.
    property var _cache: ({ "USD": 1 })
    property string _inFlight: ""
    property var _request: null

    // QML's XMLHttpRequest has no usable timeout, so a request that never
    // completes needs its own watchdog.
    property Timer _watchdog: Timer {
        interval: 10000
        onTriggered: {
            var code = root._inFlight;
            if (code.length === 0)
                return;
            root._inFlight = "";
            if (root._request !== null) {
                root._request.abort();
                root._request = null;
            }
            root.rateFailed(code);
        }
    }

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

        root._inFlight = code;
        root._watchdog.restart();

        var xhr = new XMLHttpRequest();
        root._request = xhr;

        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            // Superseded by a later pick, or already given up on by the
            // watchdog: whoever replaced it owns the outcome now.
            if (root._inFlight !== code)
                return;

            root._inFlight = "";
            root._watchdog.stop();
            root._request = null;

            if (xhr.status !== 200) {
                root.rateFailed(code);
                return;
            }
            var rate = Currency.parseFxResponse(xhr.responseText, code);
            if (rate === null) {
                root.rateFailed(code);
                return;
            }
            root._cache[code] = rate;
            root.rateReady(code, rate);
        };
        xhr.open("GET", url);
        xhr.send();
    }
}
