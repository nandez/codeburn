#!/bin/bash
set -euo pipefail

ID="dev.codeburn.plasmoid"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PKG="${SCRIPT_DIR}/package"

if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -q "^${ID}$"; then
    echo "Upgrading ${ID}..."
    kpackagetool6 --type Plasma/Applet --upgrade "${PKG}"
else
    echo "Installing ${ID}..."
    kpackagetool6 --type Plasma/Applet --install "${PKG}"
fi

echo "Done. Test with: plasmawindowed ${ID}"
