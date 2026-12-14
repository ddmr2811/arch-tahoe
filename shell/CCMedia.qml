import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

// Reproducción en curso por MPRIS. Prefiere el reproductor que suena.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    readonly property var player: {
        const list = Mpris.players.values;
        return list.find(candidate => candidate.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool available: !!player
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            ClippingRectangle {
                implicitWidth: 40
                implicitHeight: 40
                radius: 9
                color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.08)
                CCIcon {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    code: 0xF075A
                    color: Theme.textDim
                    font.pixelSize: 18
                }
                Image {
                    id: art
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    sourceSize: Qt.size(80, 80)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle || root.player?.identity || ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Theme.fontSans; font.pixelSize: 12; font.weight: Font.DemiBold
                }
                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackArtist || root.player?.identity || ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.textDim
                    font.family: Theme.fontSans; font.pixelSize: 11
                }
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6
            CCIconButton {
                code: 0xF04AE
                label: "Anterior"
                enabled: !!root.player?.canGoPrevious
                onClicked: root.player.previous()
            }
            CCIconButton {
                size: 32
                glyphSize: 20
                code: root.player?.isPlaying ? 0xF03E4 : 0xF040A
                label: root.player?.isPlaying ? "Pausa" : "Reproducir"
                enabled: !!root.player?.canTogglePlaying
                onClicked: root.player.togglePlaying()
            }
            CCIconButton {
                code: 0xF04AD
                label: "Siguiente"
                enabled: !!root.player?.canGoNext
                onClicked: root.player.next()
            }
        }
    }
}
