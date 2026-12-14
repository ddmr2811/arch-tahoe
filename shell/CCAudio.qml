import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

// Volumen y salida de PipeWire. Solo se siguen los nodos mientras está abierto.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool available: !!sink
    readonly property var sinks: detail ? Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && !!node.audio) : []
    implicitHeight: column.implicitHeight

    function nodeLabel(node) { return node ? node.description || node.nickname || node.name : ""; }
    function volumeCode(audio) {
        if (!audio || audio.muted || audio.volume <= 0.001) return 0xF0581;
        return audio.volume < 0.34 ? 0xF057F : audio.volume < 0.67 ? 0xF0580 : 0xF057E;
    }
    function setVolume(audio, value) {
        if (!audio) return;
        audio.volume = value;
        if (audio.muted && value > 0) audio.muted = false;
    }

    PwObjectTracker { objects: root.detail ? [root.sink, root.source] : [root.sink] }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: root.detail ? root.nodeLabel(root.sink) : "Sonido"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold
            }
            CCIconButton {
                code: root.sink?.audio?.muted ? 0xF0581 : 0xF057E
                tint: root.sink?.audio?.muted ? Theme.accentText : Theme.text
                label: root.sink?.audio?.muted ? "Activar sonido" : "Silenciar"
                onClicked: if (root.sink?.audio) root.sink.audio.muted = !root.sink.audio.muted
            }
            CCIconButton {
                visible: !root.detail
                code: 0xF0142
                label: "Salidas de sonido"
                onClicked: root.openPage("sound")
            }
        }
        CCSlider {
            label: "Volumen"
            code: root.volumeCode(root.sink?.audio)
            value: root.sink?.audio?.volume ?? 0
            onMoved: value => root.setVolume(root.sink?.audio, value)
        }

        Text {
            visible: root.detail
            Layout.topMargin: 6
            Layout.leftMargin: 4
            text: "Salida"
            color: Theme.textDim
            font.family: Theme.fontSans; font.pixelSize: 11; font.weight: Font.DemiBold
        }
        Repeater {
            model: ScriptModel { values: root.sinks }
            CCRow {
                required property var modelData
                code: 0xF04C3
                text: root.nodeLabel(modelData)
                current: modelData === root.sink
                trailingCode: current ? 0xF012C : 0
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }

        Text {
            visible: root.detail && !!root.source
            Layout.topMargin: 6
            Layout.leftMargin: 4
            text: "Entrada · " + root.nodeLabel(root.source)
            textFormat: Text.PlainText
            elide: Text.ElideRight
            Layout.fillWidth: true
            color: Theme.textDim
            font.family: Theme.fontSans; font.pixelSize: 11; font.weight: Font.DemiBold
        }
        CCSlider {
            visible: root.detail && !!root.source
            label: "Volumen de entrada"
            code: root.source?.audio?.muted ? 0xF036D : 0xF036C
            value: root.source?.audio?.volume ?? 0
            onMoved: value => root.setVolume(root.source?.audio, value)
        }
    }
}
