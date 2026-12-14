import QtQuick

// Botón redondo con un glifo.
Item {
    id: button
    property int code: 0
    property int size: 28
    property int glyphSize: 16
    property color tint: Theme.text
    property string label: ""
    signal clicked()
    implicitWidth: size
    implicitHeight: size
    opacity: enabled ? 1 : 0.35
    Accessible.role: Accessible.Button
    Accessible.name: label

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: area.pressed ? Theme.controlPressed : area.containsMouse ? Theme.controlHover : "transparent"
    }
    CCIcon {
        anchors.centerIn: parent
        code: button.code
        color: button.tint
        font.pixelSize: button.glyphSize
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.clicked()
    }
}
