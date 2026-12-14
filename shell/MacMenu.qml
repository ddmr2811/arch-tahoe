import QtQuick
import Quickshell

// Menú contextual del Dock.
// items: [{ label, hint, run }] or { separator: true }.
PopupWindow {
    id: root
    property var items: []

    anchor.rect.y: anchor.item ? anchor.item.height + 3 : 0
    implicitWidth: 250
    implicitHeight: column.implicitHeight + 10
    color: "transparent"
    visible: false
    grabFocus: true

    function open() { visible = true; }
    function close() { visible = false; }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Theme.isLight ? Theme.alpha("#f4f4f6", 0.97) : Theme.alpha("#2a2a2c", 0.97)
        border.width: 1
        border.color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.16)

        Column {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 5 }
            focus: true
            Keys.onEscapePressed: root.close()

            Repeater {
                model: root.items
                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool separator: !!modelData.separator
                    width: column.width
                    height: separator ? 11 : 24
                    radius: 5
                    color: !separator && hover.containsMouse ? Theme.accent : "transparent"

                    Rectangle {
                        visible: row.separator
                        anchors.centerIn: parent
                        width: parent.width - 20; height: 1
                        color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.14)
                    }
                    Text {
                        visible: !row.separator
                        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                        text: row.modelData.label || ""
                        color: hover.containsMouse ? Theme.white : Theme.text
                        font.family: Theme.fontSans; font.pixelSize: 13
                    }
                    Text {
                        visible: !row.separator
                        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        text: row.modelData.hint || ""
                        color: hover.containsMouse ? Theme.white : Theme.textDim
                        font.family: Theme.fontSans; font.pixelSize: 13
                    }
                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        enabled: !row.separator
                        hoverEnabled: true
                        onClicked: {
                            const run = row.modelData.run;
                            root.close();
                            if (run) run();
                        }
                    }
                }
            }
        }
    }
}
