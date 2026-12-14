import QtQuick
import QtQuick.Layouts

// Barra gruesa estilo Tahoe. value va de 0 a 1; moved durante el arrastre,
// committed al soltar o con la rueda.
Item {
    id: slider
    property real value: 0
    property int code: 0
    property string label: ""
    signal moved(real value)
    signal committed(real value)
    readonly property real shown: area.pressed ? area.dragValue : Math.max(0, Math.min(1, value))
    Layout.fillWidth: true
    implicitHeight: 24
    opacity: enabled ? 1 : 0.4
    Accessible.role: Accessible.Slider
    Accessible.name: label

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, Theme.isLight ? 0.1 : 0.14)
        border.width: 1
        border.color: Theme.controlEdge
    }
    Rectangle {
        id: fill
        height: parent.height
        width: Math.max(height, height + (parent.width - height) * slider.shown)
        radius: height / 2
        color: Theme.isLight ? Theme.white : Theme.alpha(Theme.white, 0.92)
        border.width: 1
        border.color: Theme.alpha(Theme.black, 0.12)
    }
    CCIcon {
        anchors { left: parent.left; leftMargin: 5; verticalCenter: parent.verticalCenter }
        width: 16
        code: slider.code
        color: "#3a3a3c"
        font.pixelSize: 13
    }
    MouseArea {
        id: area
        property real dragValue: 0
        anchors.fill: parent
        preventStealing: true
        function at(x) {
            return Math.max(0, Math.min(1, (x - track.height / 2) / Math.max(1, width - track.height)));
        }
        onPressed: mouse => { dragValue = at(mouse.x); slider.moved(dragValue); }
        onPositionChanged: mouse => { if (pressed) { dragValue = at(mouse.x); slider.moved(dragValue); } }
        onReleased: slider.committed(dragValue)
        onWheel: wheel => {
            const step = wheel.angleDelta.y > 0 ? 0.05 : wheel.angleDelta.y < 0 ? -0.05 : 0;
            if (!step) return;
            const next = Math.max(0, Math.min(1, slider.value + step));
            slider.moved(next);
            slider.committed(next);
        }
    }
}
