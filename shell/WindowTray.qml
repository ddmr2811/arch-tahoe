import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Una tarjeta por pantalla. Solo se piden imágenes de las ventanas visibles
// en este escritorio, una vez al abrir la tarjeta. No se escriben en disco.
Rectangle {
    id: tray
    required property var groups
    required property var monitor
    required property string minimizedWs
    signal selected(var target)
    property string key: ""
    property string appName: ""
    property string appIcon: ""
    property real center: 0
    property int offset: 0
    readonly property var windows: key ? groups[key] || [] : []
    readonly property int capacity: Math.max(1, Math.min(4, Math.floor((parent.width - 36) / 208)))
    readonly property int start: Math.min(offset, Math.max(0, windows.length - capacity))
    readonly property int count: Math.min(capacity, windows.length)
    function show(appKey, name, icon, xCenter) {
        appName = name;
        appIcon = icon;
        center = xCenter;
        offset = 0;
        key = appKey;
    }
    function dismiss() { key = ""; }
    // Al cerrar la última ventana, espera a que termine el cálculo del grupo.
    onCountChanged: if (!count && key) Qt.callLater(clearEmpty)
    function clearEmpty() { if (!windows.length) dismiss(); }
    visible: count > 0
    x: Math.max(6, Math.min(parent.width - width - 6, Math.round(center - width / 2)))
    width: Math.min(parent.width - 12, Math.max(1, count) * 208 + 12)
    height: 178
    radius: 21
    color: Theme.alpha(Theme.glassFill, Theme.isLight ? 0.88 : 0.82)
    border.color: Theme.glassRim

    RectangularShadow {
        z: -1
        anchors.fill: parent
        radius: tray.radius
        blur: 16
        spread: -3
        offset.y: 3
        color: Theme.alpha(Theme.black, Theme.glassShadow)
    }
    Row {
        id: arrows
        anchors { right: parent.right; rightMargin: 10; top: parent.top; topMargin: 6 }
        visible: tray.windows.length > tray.capacity
        spacing: 4
        Repeater {
            model: [-1, 1]
            Rectangle {
                required property int modelData
                enabled: modelData < 0 ? tray.start > 0 : tray.start + tray.count < tray.windows.length
                opacity: enabled ? 1 : 0.4
                width: 28; height: 24; radius: 12
                color: nav.containsMouse ? Theme.controlHover : Theme.control
                Text {
                    anchors.centerIn: parent
                    text: parent.modelData < 0 ? "‹" : "›"
                    font.pixelSize: 20; color: Theme.text
                }
                MouseArea {
                    id: nav
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: tray.offset = Math.max(0, tray.start + parent.modelData * tray.capacity)
                }
            }
        }
    }
    Text {
        anchors { left: parent.left; leftMargin: 16; top: parent.top; topMargin: 9 }
        width: tray.width - 32 - (arrows.visible ? arrows.width : 0)
        text: tray.appName + (tray.windows.length > 1 ? "  ·  " + tray.windows.length + " ventanas" : "")
        font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold
        color: Theme.text
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    Row {
        anchors { left: parent.left; leftMargin: 10; top: parent.top; topMargin: 35 }
        spacing: 8
        Repeater {
            // Los cuatro receptores sobreviven al cierre de la tarjeta y
            // terminan la petición en curso aunque se quite el puntero.
            model: 4
            Rectangle {
                id: card
                required property int index
                visible: index < tray.count
                readonly property var target: visible ? tray.windows[tray.start + index] ?? null : null
                readonly property var client: Hyprland.toplevels.values.find(t => t.wayland === target)
                readonly property bool minimized: !!target?.minimized || client?.workspace?.name === tray.minimizedWs
                readonly property bool here: !!client?.workspace && client.workspace === tray.monitor?.activeWorkspace
                width: (tray.width - 12) / Math.max(1, tray.count) - 8
                height: 133
                radius: 13
                color: choose.pressed ? Theme.controlPressed : choose.containsMouse ? Theme.controlHover : Theme.control
                border.width: choose.containsMouse ? 2 : 1
                border.color: choose.containsMouse ? Theme.accent : target?.activated ? Theme.accentText : Theme.controlEdge

                Item {
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 7 }
                    height: 96
                    ScreencopyView {
                        id: shot
                        anchors.fill: parent
                        // Hyprland puede responder después de retirar la tarjeta.
                        // Retiene el receptor un instante, nunca una imagen ajena.
                        readonly property var wanted: card.here && !card.minimized ? card.target : null
                        onWantedChanged: settle.restart()
                        Timer {
                            id: settle
                            interval: shot.wanted && !shot.captureSource ? 90 : 320
                            onTriggered: shot.captureSource = shot.wanted
                        }
                        paintCursor: false
                        live: false
                        visible: hasContent && wanted !== null && captureSource === wanted
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        visible: !shot.visible
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 40; height: 40
                            source: tray.appIcon
                            fillMode: Image.PreserveAspectFit
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: card.minimized ? "Minimizada" : card.client?.workspace && !card.here
                                ? "Escritorio " + card.client.workspace.id : "Activar ventana"
                            font.family: Theme.fontSans; font.pixelSize: 12
                            color: Theme.textSoft
                        }
                    }
                }
                Text {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
                    width: parent.width - 18
                    text: card.target?.title || tray.appName
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignHCenter
                    font.family: Theme.fontSans; font.pixelSize: 12
                    font.weight: card.target?.activated ? Font.DemiBold : Font.Normal
                    color: Theme.text
                }
                MouseArea {
                    id: choose
                    anchors.fill: parent
                    hoverEnabled: true
                    property var pressedWindow: null
                    onPressed: pressedWindow = card.target
                    onClicked: if (card.target && card.target === pressedWindow) tray.selected(card.target)
                }
            }
        }
    }
}
