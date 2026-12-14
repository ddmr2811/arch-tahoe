import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

// Bluetooth mediante BlueZ. La búsqueda solo corre con el detalle abierto.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool on: !!adapter && adapter.enabled
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var connected: devices.filter(device => device.connected)
    implicitHeight: column.implicitHeight

    function iconFor(device) {
        const icon = device.icon || "";
        if (icon.startsWith("audio-head")) return 0xF02CB;
        if (icon.startsWith("audio")) return 0xF04C3;
        if (icon === "input-mouse") return 0xF037D;
        if (icon === "input-keyboard") return 0xF030C;
        if (icon.startsWith("phone")) return 0xF011C;
        return 0xF00AF;
    }
    function label(device) { return device.name || device.deviceName || device.address; }

    Binding {
        target: root.adapter
        property: "discovering"
        value: true
        when: root.detail && root.on
        restoreMode: Binding.RestoreBindingOrValue
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 4

        CCToggle {
            code: root.on ? 0xF00AF : 0xF00B2
            title: "Bluetooth"
            subtitle: !root.on ? "Desactivado"
                    : root.connected.length ? root.connected.map(device => root.label(device)).join(", ") : "Activado"
            active: root.on
            hasDetail: !root.detail
            onToggled: root.adapter.enabled = !root.adapter.enabled
            onDetailRequested: root.openPage("bluetooth")
        }

        Repeater {
            model: [
                { "title": "Mis dispositivos", "paired": true },
                { "title": "Otros dispositivos", "paired": false }
            ]
            ColumnLayout {
                id: group
                required property var modelData
                readonly property var items: root.detail && root.on
                        ? root.devices.filter(device => (device.paired || device.bonded) === group.modelData.paired
                                                        && (group.modelData.paired || !!device.name))
                              .sort((a, b) => (b.connected - a.connected) || root.label(a).localeCompare(root.label(b)))
                        : []
                visible: items.length > 0 || (root.detail && root.on && group.modelData.paired)
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 2

                Text {
                    text: group.modelData.title
                    color: Theme.textDim
                    font.family: Theme.fontSans; font.pixelSize: 11; font.weight: Font.DemiBold
                    Layout.leftMargin: 4
                }
                Text {
                    visible: group.items.length === 0
                    text: "Ninguno"
                    color: Theme.textDim
                    font.family: Theme.fontSans; font.pixelSize: 12
                    Layout.leftMargin: 4
                }
                Repeater {
                    model: ScriptModel { values: group.items }
                    CCRow {
                        required property var modelData
                        code: root.iconFor(modelData)
                        text: root.label(modelData)
                        current: modelData.connected
                        busy: modelData.pairing
                        trailing: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + " %" : ""
                        onClicked: {
                            if (!modelData.paired && !modelData.bonded) modelData.pair();
                            else if (modelData.connected) modelData.disconnect();
                            else modelData.connect();
                        }
                    }
                }
            }
        }
    }
}
