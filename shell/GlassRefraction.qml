import QtQuick

// Cristal que refracta un fondo estático. `source` es una textura (por ejemplo
// un ShaderEffectSource con live: false) que cubre `sourceArea`, expresada en
// las coordenadas del padre de este elemento. No se redibuja el fondo: solo el
// muestreo, y solo cuando cambia la geometría.
ShaderEffect {
    id: glass

    property var source: null
    property rect sourceArea: Qt.rect(0, 0, 1, 1)
    property real radius: 22
    property real bevel: 14
    property real strength: 9
    property real dispersion: 0.35
    property real blur: 3
    property real rim: 0.05

    readonly property bool ready: status === ShaderEffect.Compiled && source !== null

    readonly property vector2d size: Qt.vector2d(Math.max(1, width), Math.max(1, height))
    readonly property rect region: Qt.rect(
        (x - sourceArea.x) / Math.max(1, sourceArea.width),
        (y - sourceArea.y) / Math.max(1, sourceArea.height),
        width / Math.max(1, sourceArea.width),
        height / Math.max(1, sourceArea.height))

    fragmentShader: Theme.refraction ? Qt.resolvedUrl("shaders/glass_refraction.frag.qsb") : ""
    onStatusChanged: if (status === ShaderEffect.Error) console.warn("GlassRefraction:", log)
}
