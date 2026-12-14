import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire

Scope {
    id: desktop
    required property var display
    required property bool opened
    signal toggle()
    readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    SystemClock { id: clock; precision: SystemClock.Minutes }

    PanelWindow {
        screen: desktop.display
        visible: Quickshell.env("TAHOE_WALLPAPER") !== "keep"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Background
        mask: Region {}
        Canvas {
            anchors.fill: parent
            onPaint: {
                const c = getContext("2d");
                const light = Theme.isLight;
                const colors = light
                    ? ["#c1eaff","#72bdfc","#5089ee","#b4d7ff","#8ce9e7","#307ddd","#31499a"]
                    : ["#101930","#1a367e","#3d73de","#7bd8ff","#216faf","#183880","#070e2c"];
                c.reset();
                c.scale(width, height);
                for (let i = 0; i < 6; ++i) {
                    const y = i === 0 ? -1 : 0.19 + i * 0.115;
                    const g = c.createLinearGradient(0, Math.max(0,y-0.18), 0.25, y+0.65);
                    g.addColorStop(0, colors[i]);
                    g.addColorStop(1, colors[i+1]);
                    c.fillStyle = g;
                    c.beginPath();
                    c.moveTo(0,y);
                    c.bezierCurveTo(0.39,y+0.38,0.64,y-0.56+i*0.06,1,y-0.19);
                    c.lineTo(1,1); c.lineTo(0,1); c.closePath(); c.fill();
                }
            }
        }
    }

    component LabelText: Text {
        color: Theme.text
        font.family: Theme.fontSans
        font.pixelSize: 14
        height: 28
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
    }
    PanelWindow {
        id: bar
        screen: desktop.display
        anchors { top: true; left: true; right: true }
        implicitHeight: 28
        exclusiveZone: 28
        WlrLayershell.namespace: "arch-tahoe-bar"
        color: Theme.alpha(Theme.glassFill, Quickshell.env("TAHOE_WALLPAPER") === "keep" ? 0.76 : 0.12)
        Row {
            x: 16
            spacing: 15
            LabelText {
                text: "\uf303"; font.family: Theme.symbols; font.pixelSize: 18
                MouseArea { anchors.fill: parent; onClicked: desktop.toggle() }
            }
            LabelText {
                readonly property string app: ToplevelManager.activeToplevel?.appId ?? ""
                text: app ? (DesktopEntries.heuristicLookup(app)?.name || app) : "Arch Linux"
                font.weight: Font.Medium
                width: Math.min(implicitWidth, Math.max(0, rightRow.x - 64))
                elide: Text.ElideRight
            }
        }
        Row {
            id: rightRow
            anchors.right: parent.right; anchors.rightMargin: 16
            spacing: 14
            Repeater {
                model: SystemTray.items
                Item {
                    required property var modelData
                    width: 18; height: 28
                    Image { anchors.centerIn: parent; source: parent.modelData.icon; width: 18; height: 18 }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: event => {
                            const item = parent.modelData;
                            if (event.button === Qt.RightButton || item.onlyMenu) {
                                if (item.hasMenu) item.display(bar, mapToItem(bar.contentItem,0,0).x, 28);
                            } else item.activate();
                        }
                    }
                }
            }
            LabelText {
                visible: desktop.audio !== null
                text: desktop.audio?.muted ? "\uf6a9" : "\uf028"
                font.family: Theme.symbols
                MouseArea {
                    anchors.fill: parent
                    onClicked: if (desktop.audio) desktop.audio.muted = !desktop.audio.muted
                    onWheel: event => {
                        if (desktop.audio) desktop.audio.volume = Math.max(0, Math.min(1,desktop.audio.volume + Math.sign(event.angleDelta.y)*0.05));
                    }
                }
            }
            LabelText {
                text: "\uf002"; font.family: Theme.symbols
                MouseArea { anchors.fill: parent; onClicked: desktop.toggle() }
            }
            LabelText { text: Qt.formatDateTime(clock.date, "ddd d MMM   HH:mm") }
        }
    }

    PanelWindow {
        screen: desktop.display
        visible: desktop.opened
        anchors { top: true; bottom: true; left: true; right: true }
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "arch-tahoe-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "#26000000"
        onVisibleChanged: if (visible) { search.clear(); search.forceActiveFocus(); }
        MouseArea { anchors.fill: parent; onClicked: desktop.toggle() }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(540,parent.width-24); height: Math.min(460,parent.height-24)
            radius: 26; color: Theme.alpha(Theme.glassFill, 0.87)
            border.color: Theme.glassRim
            MouseArea { anchors.fill: parent }
            TextField {
                id: search
                x: 16; y: 16; width: parent.width-32; height: 46
                placeholderText: "Buscar aplicaciones"
                color: Theme.text; placeholderTextColor: Theme.textDim
                leftPadding: 16; font.family: Theme.fontSans; font.pixelSize: 18
                background: Rectangle { radius: 15; color: Theme.control }
                Keys.onEscapePressed: desktop.toggle()
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                onAccepted: if (list.currentItem) list.currentItem.launch()
            }
            ListView {
                id: list
                x: 16; y: 74; width: parent.width-32; height: parent.height-90
                clip: true
                model: DesktopEntries.applications.values.filter(e => e.name.toLowerCase().includes(search.text.toLowerCase())).sort((a,b) => a.name.localeCompare(b.name))
                onModelChanged: currentIndex = 0
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    function launch() { desktop.toggle(); modelData.execute(); }
                    width: list.width; height: 48; radius: 12
                    color: ListView.isCurrentItem ? Theme.accent : hover.containsMouse ? Theme.controlHover : "transparent"
                    AppIcon {
                        x: 10; y: 7; width: 34; height: 34
                        name: parent.modelData.icon || ""
                        label: parent.modelData.name
                    }
                    LabelText {
                        x: 56; y: 10; width: parent.width-70
                        text: parent.modelData.name; elide: Text.ElideRight
                        color: parent.ListView.isCurrentItem ? "white" : Theme.text
                    }
                    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: parent.launch() }
                }
            }
        }
    }
}
