import QtQuick
import QtQuick.Layouts

// Carga una sección por archivo. Si su módulo de Quickshell no existe o el
// servicio no responde, la sección queda oculta sin romper el resto.
Loader {
    id: slot
    property string file: ""
    property bool detail: false
    signal openPage(string name)
    readonly property bool shown: status === Loader.Ready && !!item && item.available === true
    visible: shown
    Layout.fillWidth: true
    Component.onCompleted: setSource(Qt.resolvedUrl(file), { "detail": detail })

    Connections {
        target: slot.item
        ignoreUnknownSignals: true
        function onOpenPage(name) { slot.openPage(name); }
    }
}
