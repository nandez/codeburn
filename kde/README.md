# CodeBurn Plasma Widget (spike)

A Plasma 6 widget that shows your CodeBurn spend in the panel, mirroring the
existing `gnome/` extension and `mac/` menubar. It shells out to the `codeburn`
CLI and parses `--format menubar-json`, exactly as those clients do.

**Status: this is a spike, not a finished widget.** One of the six popup views
(Activity) is implemented, to measure what the remaining five would cost. See
[Scope](#scope) below.

## Requirements

- Plasma 6.0 or newer (developed against 6.7.3)
- The `codeburn` CLI on your `PATH` (`npm install -g codeburn`)

## Install

```bash
./kde/install.sh
```

This wraps `kpackagetool6 --install`, or `--upgrade` if the widget is already
installed. Then add "CodeBurn Monitor" to a panel the usual way, or run it
standalone:

```bash
plasmawindowed dev.codeburn.plasmoid
```

## If the widget shows `!`

`plasmashell` does not inherit your interactive shell's `PATH`, so a `codeburn`
installed via nvm, volta, fnm, asdf or pnpm is often invisible to it. The widget
prepends the usual install locations (see `additionalPaths()` in
`package/contents/ui/lib/cli.mjs`), but if yours is somewhere else, set an
absolute path in the widget's settings:

> Right click the widget → Configure CodeBurn Monitor → CodeBurn executable

Check what the CLI itself reports first:

```bash
codeburn status --format menubar-json --period today --no-optimize
```

## Layout

```
package/contents/
├── config/          KConfigXT schema + config page declaration
└── ui/
    ├── main.qml                  PlasmoidItem: owns state and the refresh
    ├── CodeBurnClient.qml        the only file that touches a subprocess
    ├── CompactRepresentation.qml the panel number
    ├── FullRepresentation.qml    the popup
    ├── ConfigGeneral.qml         settings page
    ├── views/ActivityView.qml    the one ported view
    ├── components/               PeriodTabs, ActivityRow
    └── lib/*.mjs                 pure logic, imported by QML and by vitest
```

`lib/*.mjs` holds everything testable and knows nothing about QML.
Representations and views are pure renderers driven by properties; `main.qml`
owns all state.

## Tests

The pure logic is covered by the repo's existing vitest setup — QML imports the
same `.mjs` files the tests import, so there is no duplicated logic:

```bash
npx vitest run tests/kde/
```

## Notes for anyone extending this

Two things cost time to discover, both verified against Plasma 6.7.3:

- **QML's JS engine rejects object spread.** `{ ...obj }` in an object literal
  fails to parse with ``Unexpected token `...'``, which surfaces only as
  "Script … unavailable" at load time. Use `Object.assign()`. Array spread
  (`[...xs]`) and numeric separators (`1_000_000`) are fine. `.mjs` ES modules
  themselves import cleanly.
- **`plasmoid.rootItem` does not resolve.** It is a Plasma 5-ism; no Plasma 6
  applet shipped on a current system uses it. Pass state into representations as
  properties and take actions back out as signals, which is what KDE's own
  kdeconnect applet does.

## Scope

Implemented: panel number, popup with hero total, period tabs (Today / Week /
30d / Month), Activity view, executable-path and refresh-interval settings.

Not implemented (deliberately — this is a spike): Trend, Forecast, Pulse, Stats
and Findings views, the currency picker with live FX, per-provider filter tabs,
budget alerts, and insight pills. All exist in `gnome/indicator.js`.

## Credit

`lib/cli.mjs` is a port of `gnome/dataClient.js` (MIT, getagentseal/codeburn).
