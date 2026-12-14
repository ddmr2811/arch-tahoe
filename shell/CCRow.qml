import QtQuick
import QtQuick.Layouts

// Fila de lista en las vistas de detalle.
Rectangle {
    id: row
    property int code: 0
    property string text: ""
    property string trailing: ""
    property int trailingCode: 0
    property bool current: false
    property bool busy: false
    signal clicked()
    Layout.fillWidth: true
    implicitHeight: 32
    radius: 8
    color: area.containsMouse ? Theme.controlHover : "transparent"
    Accessible.role: Accessible.Button
    Accessible.name: text

    Rectangle {
        id: badge
        width: 24; height: 24
        radius: 12
        anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter }
        color: row.current ? Theme.accent : Theme.control
        CCIcon {
            anchors.centerIn: parent
            code: row.code
            font.pixelSize: 13
            color: row.current ? Theme.white : Theme.text
        }
    }
    Text {
        anchors { left: badge.right; leftMargin: 8; right: tail.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
        text: row.text
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.text
        font.family: Theme.fontSans; font.pixelSize: 13
    }
    Item {
        id: tail
        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        implicitWidth: row.trailingCode && !row.busy ? glyph.implicitWidth : label.implicitWidth
        implicitHeight: 16
        CCIcon {
            id: glyph
            anchors.centerIn: parent
            visible: row.trailingCode !== 0 && !row.busy
            code: row.trailingCode
            font.pixelSize: 13
            color: Theme.accentText
        }
        Text {
            id: label
            anchors.centerIn: parent
            visible: !glyph.visible
            text: row.busy ? "…" : row.trailing
            textFormat: Text.PlainText
            color: Theme.textDim
            font.family: Theme.fontSans; font.pixelSize: 12
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.clicked()
    }
}
