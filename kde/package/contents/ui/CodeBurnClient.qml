import QtQuick
import org.kde.plasma.plasma5support as P5Support

import "lib/cli.mjs" as Cli
import "lib/payload.mjs" as Payload

Item {
    id: root

    property string codeburnPath: ""
    property bool includeOptimize: false
    readonly property bool busy: _inFlight.length > 0

    property string _inFlight: ""

    signal loaded(var data)
    signal failed(string message)

    // Mirrors gnome/dataClient.js: one request at a time, later calls win.
    function fetch(period, provider) {
        if (_inFlight.length > 0)
            source.disconnectSource(_inFlight);

        var cmd = Cli.buildCommand(period, provider, codeburnPath, includeOptimize);
        _inFlight = cmd;
        source.connectSource(cmd);
    }

    P5Support.DataSource {
        id: source
        engine: "executable"
        connectedSources: []

        onNewData: function (sourceName, data) {
            disconnectSource(sourceName);
            if (sourceName === root._inFlight)
                root._inFlight = "";

            if (data["exit code"] !== 0) {
                var err = (data["stderr"] || "").trim();
                root.failed(err.length > 0 ? err : "CodeBurn CLI exited with an error");
                return;
            }

            var parsed = Payload.parsePayload(data["stdout"] || "");
            if (!parsed.ok) {
                root.failed(parsed.error);
                return;
            }
            root.loaded(parsed);
        }
    }
}
