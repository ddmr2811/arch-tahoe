import QtQuick
import Quickshell

Item {
    id: tile
    required property string name
    required property string label
    readonly property string source: !visible || !name ? "" : name.startsWith("/")
        ? "file://" + name : Quickshell.iconPath(name, true)
    Image {
        id: image
        anchors.fill: parent
        source: tile.source
        sourceSize: Qt.size(128, 128)
        fillMode: Image.PreserveAspectFit
        smooth: true; mipmap: true; asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: parent.width * 0.04
        visible: image.status === Image.Error || image.status === Image.Null
        radius: width * 0.23
        gradient: Gradient {
            GradientStop { position: 0; color: "#8797bb" }
            GradientStop { position: 1; color: "#475577" }
        }
        Text {
            anchors.centerIn: parent
            text: (tile.label.trim().charAt(0) || "?").toUpperCase()
            color: "white"; font.family: Theme.fontSans
            font.pixelSize: Math.max(1, Math.round(parent.height*0.57))
        }
    }
}
