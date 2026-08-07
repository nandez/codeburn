import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Flickable {
    id: tabs

    property string current: "all"
    signal providerSelected(string provider)

    // Mirrors PROVIDERS in gnome/indicator.js:32-47.
    readonly property var providers: [
        { id: "all",       label: "All"       },
        { id: "claude",    label: "Claude"    },
        { id: "codex",     label: "Codex"     },
        { id: "cursor",    label: "Cursor"    },
        { id: "copilot",   label: "Copilot"   },
        { id: "devin",     label: "Devin"     },
        { id: "opencode",  label: "OpenCode"  },
        { id: "pi",        label: "Pi"        },
        { id: "droid",     label: "Droid"     },
        { id: "gemini",    label: "Gemini"    },
        { id: "kilo-code", label: "Kilo Code" },
        { id: "kiro",      label: "Kiro"      },
        { id: "kimi",      label: "Kimi"      },
        { id: "roo-code",  label: "Roo Code"  }
    ]

    implicitHeight: strip.implicitHeight
    contentWidth: strip.implicitWidth
    contentHeight: strip.implicitHeight
    flickableDirection: Flickable.HorizontalFlick
    clip: true

    RowLayout {
        id: strip
        spacing: Kirigami.Units.smallSpacing

        Repeater {
            model: tabs.providers
            PlasmaComponents.Button {
                text: modelData.label
                checkable: true
                checked: tabs.current === modelData.id
                autoExclusive: true
                onClicked: tabs.providerSelected(modelData.id)
            }
        }
    }
}
