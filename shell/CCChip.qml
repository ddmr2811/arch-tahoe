import QtQuick
import QtQuick.Layouts

// Casilla cuadrada de personalización.
Rectangle {
    id: chip
    property int code: 0
    property string text: ""
    property bool active: false
    signal toggled()
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 70
    radius: 14
    color: area.pressed ? Theme.controlPressed : area.containsMouse ? Theme.controlHover : Theme.control
    border.width: 1
    border.color: Theme.controlEdge
    opacity: enabled ? 1 : 0.4
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: active

    Rectangle {
        id: dot
        width: 28; height: 28
        radius: 14
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 9 }
        color: chip.active ? Theme.accent : Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.08)
        CCIcon {
            anchors.centerIn: parent
            code: chip.code
            color: chip.active ? Theme.white : Theme.text
        }
    }
    Text {
        anchors { left: parent.left; right: parent.right; top: dot.bottom; topMargin: 5; margins: 4 }
        text: chip.text
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        maximumLineCount: 2
        elide: Text.ElideRight
        color: Theme.textSoft
        font.family: Theme.fontSans; font.pixelSize: 11
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: chip.toggled()
    }
}
