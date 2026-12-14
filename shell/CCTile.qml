import QtQuick
import QtQuick.Layouts

// Módulo de cristal del centro de control. Los hijos van en una columna.
Rectangle {
    id: tile
    default property alias content: box.data
    property int padding: 12
    property alias spacing: box.spacing
    implicitWidth: box.implicitWidth + padding * 2
    implicitHeight: box.implicitHeight + padding * 2
    radius: 18
    color: Theme.control
    border.width: 1
    border.color: Theme.controlEdge

    ColumnLayout {
        id: box
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: tile.padding }
        spacing: 8
    }
}
