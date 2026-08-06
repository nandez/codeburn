import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    compactRepresentation: PlasmaComponents.Label {
        text: "CB"
    }

    fullRepresentation: PlasmaComponents.Label {
        text: "CodeBurn"
    }
}
