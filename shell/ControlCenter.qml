import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

// Centro de control de la barra superior. Cerrado, solo existe el botón: el
// panel y sus servicios se crean al abrir y se destruyen al cerrar.
Item {
    id: root
    width: 24
    height: 28
    implicitWidth: 24
    implicitHeight: 28

    readonly property int shadowPad: 14
    readonly property bool open: popup.visible
    property bool loaded: false
    property string page: ""
    property double closedAt: 0
    readonly property var pages: ({
        "wifi": { "file": "CCNetwork.qml", "title": "Wi‑Fi" },
        "bluetooth": { "file": "CCBluetooth.qml", "title": "Bluetooth" },
        "sound": { "file": "CCAudio.qml", "title": "Sonido" }
    })

    function toggle() {
        if (popup.visible) {
            close();
            return;
        }
        // El clic que cierra el popup al pulsar fuera no debe reabrirlo.
        if (Date.now() - closedAt < 250) return;
        page = "";
        loaded = true;
        popup.visible = true;
    }
    function close() { popup.visible = false; }

    Accessible.role: Accessible.Button
    Accessible.name: "Centro de control"

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        radius: 6
        color: root.open ? Theme.controlHover : button.containsMouse ? Theme.control : "transparent"
    }
    Column {
        anchors.centerIn: parent
        spacing: 3
        Repeater {
            model: 2
            Rectangle {
                required property int index
                width: 15; height: 6
                radius: 3
                color: "transparent"
                border.width: 1.2
                border.color: Theme.text
                Rectangle {
                    width: 4; height: 4
                    radius: 2
                    x: parent.index === 0 ? 1 : parent.width - width - 1
                    y: 1
                    color: Theme.text
                }
            }
        }
    }
    MouseArea {
        id: button
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.toggle()
    }

    PopupWindow {
        id: popup
        anchor.item: root
        anchor.rect.x: root.width - implicitWidth + root.shadowPad
        anchor.rect.y: root.height + 6 - root.shadowPad
        implicitWidth: 336 + root.shadowPad * 2
        implicitHeight: Math.max(1, (panel.item ? panel.item.implicitHeight : 0) + root.shadowPad * 2)
        color: "transparent"
        visible: false
        grabFocus: true
        mask: Region { item: panel.item ? panel.item.glass : null }
        onVisibleChanged: if (!visible) {
            root.closedAt = Date.now();
            root.loaded = false;
            root.page = "";
        }

        Loader {
            id: panel
            active: root.loaded
            focus: true
            x: root.shadowPad
            y: root.shadowPad
            width: popup.implicitWidth - root.shadowPad * 2
            sourceComponent: panelComponent
        }
    }

    Component {
        id: panelComponent

        Item {
            id: body
            property alias glass: glass
            implicitHeight: content.implicitHeight + 24
            focus: true
            transformOrigin: Item.TopRight
            Keys.onEscapePressed: root.page ? root.page = "" : root.close()
            Component.onCompleted: if (!Theme.eco) intro.start()

            ParallelAnimation {
                id: intro
                NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
                NumberAnimation { target: body; property: "scale"; from: 0.96; to: 1; duration: 180; easing.type: Easing.OutCubic }
            }

            RectangularShadow {
                anchors.fill: glass
                visible: !Theme.eco
                radius: glass.radius
                color: Theme.alpha(Theme.black, Theme.glassShadow)
                blur: 24
                spread: -4
                offset.y: 6
            }

            Rectangle {
                id: glass
                anchors.fill: parent
                radius: 26
                readonly property bool clear: Theme.refraction && Theme.effectsAvailable && !Theme.eco
                color: Theme.alpha(Theme.glassFill, clear ? Math.max(0.8, Theme.glassFill.a) : 0.96)
                border.width: 1
                border.color: Theme.alpha(Theme.black, Theme.isLight ? 0.14 : 0.45)

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: glass.radius - 1
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.alpha(Theme.white, Theme.isLight ? 0.6 : 0.12)
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.alpha(Theme.white, Theme.glassSheen + 0.06) }
                        GradientStop { position: 0.25; color: "transparent" }
                        GradientStop { position: 1; color: "transparent" }
                    }
                }
            }

            Loader {
                id: content
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                sourceComponent: root.page ? detailPage : mainPage
            }
        }
    }

    Component {
        id: mainPage

        ColumnLayout {
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                visible: connectivity.visible || media.visible

                CCTile {
                    id: connectivity
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    visible: network.shown || bluetooth.shown
                    spacing: 4
                    CCSlot { id: network; file: "CCNetwork.qml"; onOpenPage: name => root.page = name }
                    CCSlot { id: bluetooth; file: "CCBluetooth.qml"; onOpenPage: name => root.page = name }
                }
                CCTile {
                    id: media
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    visible: player.shown
                    CCSlot { id: player; file: "CCMedia.qml" }
                }
            }
            CCTile {
                Layout.fillWidth: true
                visible: brightness.shown
                CCSlot { id: brightness; file: "CCBrightness.qml" }
            }
            CCTile {
                Layout.fillWidth: true
                visible: audio.shown
                CCSlot { id: audio; file: "CCAudio.qml"; onOpenPage: name => root.page = name }
            }
            CCTile {
                Layout.fillWidth: true
                CCSlot { file: "CCPersonalize.qml" }
            }
        }
    }

    Component {
        id: detailPage

        ColumnLayout {
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                CCIconButton {
                    code: 0xF0141
                    label: "Volver"
                    onClicked: root.page = ""
                }
                Text {
                    Layout.fillWidth: true
                    text: root.pages[root.page]?.title ?? ""
                    color: Theme.text
                    font.family: Theme.fontSans; font.pixelSize: 15; font.weight: Font.Bold
                }
            }
            CCTile {
                Layout.fillWidth: true
                CCSlot {
                    id: detail
                    file: root.pages[root.page]?.file ?? ""
                    detail: true
                }
                Text {
                    visible: detail.status !== Loader.Loading && !detail.shown
                    text: "No disponible"
                    color: Theme.textDim
                    font.family: Theme.fontSans; font.pixelSize: 12
                }
            }
        }
    }
}
