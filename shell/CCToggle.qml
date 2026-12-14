import QtQuick
import QtQuick.Layouts

// Interruptor de módulo: círculo que activa y texto que abre el detalle.
Item {
    id: toggle
    property int code: 0
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool canToggle: true
    property bool hasDetail: false
    signal toggled()
    signal detailRequested()
    Layout.fillWidth: true
    implicitHeight: 38
    Accessible.role: Accessible.CheckBox
    Accessible.name: title
    Accessible.checkable: true
    Accessible.checked: active

    Rectangle {
        id: dot
        width: 30; height: 30
        radius: 15
        anchors.verticalCenter: parent.verticalCenter
        color: toggle.active ? Theme.accent : dotArea.containsMouse ? Theme.controlHover : Theme.control
        border.width: toggle.active ? 0 : 1
        border.color: Theme.controlEdge
        opacity: toggle.canToggle ? 1 : 0.45
        scale: dotArea.pressed ? 0.92 : 1
        Behavior on scale { enabled: !Theme.eco; NumberAnimation { duration: 90 } }
        CCIcon {
            anchors.centerIn: parent
            code: toggle.code
            color: toggle.active ? Theme.white : Theme.text
        }
        MouseArea {
            id: dotArea
            anchors.fill: parent
            enabled: toggle.canToggle
            hoverEnabled: true
            onClicked: toggle.toggled()
        }
    }
    Column {
        anchors { left: dot.right; leftMargin: 8; right: parent.right; verticalCenter: parent.verticalCenter }
        Text {
            width: parent.width
            text: toggle.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: toggle.subtitle
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.textDim
            font.family: Theme.fontSans; font.pixelSize: 11
        }
    }
    MouseArea {
        anchors { left: dot.right; right: parent.right; top: parent.top; bottom: parent.bottom }
        enabled: toggle.hasDetail || toggle.canToggle
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.hasDetail ? toggle.detailRequested() : toggle.toggled()
    }
}
