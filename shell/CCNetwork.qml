import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

// Wi-Fi y cable mediante NetworkManager. El escáner solo corre con el detalle abierto.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    readonly property bool available: Networking.backend === NetworkBackendType.NetworkManager
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(device => device.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(device => device.type === DeviceType.Wired && device.connected) ?? null
    readonly property var current: wifi ? wifi.networks.values.find(network => network.connected) ?? null : null
    readonly property bool wifiOn: Networking.wifiEnabled && Networking.wifiHardwareEnabled
    property var pskTarget: null
    implicitHeight: column.implicitHeight

    function strengthCode(strength) {
        return strength > 0.75 ? 0xF0928 : strength > 0.5 ? 0xF0925 : strength > 0.25 ? 0xF0922 : 0xF091F;
    }
    function secured(network) {
        return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
    }

    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: true
        when: root.detail && !!root.wifi && root.wifiOn
        restoreMode: Binding.RestoreBindingOrValue
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 4

        CCToggle {
            visible: !!root.wifi || !root.wired
            code: root.wifiOn ? 0xF05A9 : 0xF05AA
            title: "Wi‑Fi"
            subtitle: !Networking.wifiHardwareEnabled ? "Bloqueado" : !root.wifiOn ? "Desactivado"
                    : root.current ? root.current.name : "Sin conexión"
            active: root.wifiOn
            canToggle: !!root.wifi && Networking.wifiHardwareEnabled
            hasDetail: !root.detail && !!root.wifi
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onDetailRequested: root.openPage("wifi")
        }
        CCToggle {
            visible: !!root.wired && (!root.wifi || root.detail || !root.current)
            code: 0xF0200
            title: "Ethernet"
            subtitle: root.wired ? (root.wired.linkSpeed > 0 ? root.wired.linkSpeed + " Mb/s" : "Conectado") : ""
            active: true
            canToggle: false
        }

        Rectangle {
            visible: root.detail && root.wifiOn
            Layout.fillWidth: true
            Layout.topMargin: 4
            implicitHeight: 1
            color: Theme.controlEdge
        }
        Text {
            visible: root.detail && root.wifiOn && list.count === 0
            Layout.fillWidth: true
            Layout.margins: 6
            text: "Buscando redes…"
            color: Theme.textDim
            font.family: Theme.fontSans; font.pixelSize: 12
        }
        Repeater {
            id: list
            model: ScriptModel {
                values: root.detail && root.wifiOn && root.wifi
                        ? root.wifi.networks.values.slice()
                              .sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))
                              .slice(0, 14)
                        : []
            }
            ColumnLayout {
                id: entry
                required property var modelData
                property bool failed: false
                Layout.fillWidth: true
                spacing: 2

                Connections {
                    target: entry.modelData
                    function onConnectionFailed(reason) {
                        entry.failed = true;
                        if (!entry.modelData.known && root.secured(entry.modelData)) root.pskTarget = entry.modelData;
                    }
                    function onConnectedChanged() { if (entry.modelData.connected) entry.failed = false; }
                }
                CCRow {
                    code: root.strengthCode(entry.modelData.signalStrength)
                    text: entry.modelData.name
                    current: entry.modelData.connected
                    busy: entry.modelData.stateChanging
                    trailing: entry.failed ? "Error" : ""
                    trailingCode: entry.failed ? 0 : entry.modelData.connected ? 0xF012C : root.secured(entry.modelData) ? 0xF033E : 0
                    onClicked: {
                        const network = entry.modelData;
                        if (network.connected) return;
                        entry.failed = false;
                        if (network.known || !root.secured(network)) {
                            root.pskTarget = null;
                            network.connect();
                        } else {
                            root.pskTarget = root.pskTarget === network ? null : network;
                        }
                    }
                }
                Rectangle {
                    visible: root.pskTarget === entry.modelData
                    Layout.fillWidth: true
                    Layout.leftMargin: 36
                    implicitHeight: 28
                    radius: 7
                    color: Theme.alpha(Theme.isLight ? Theme.white : Theme.black, 0.4)
                    border.width: 1
                    border.color: psk.activeFocus ? Theme.accent : Theme.controlEdge
                    onVisibleChanged: { psk.text = ""; if (visible) psk.forceActiveFocus(); }
                    TextInput {
                        id: psk
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        clip: true
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.family: Theme.fontSans; font.pixelSize: 12
                        Accessible.name: "Contraseña de " + entry.modelData.name
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !psk.text
                            text: "Contraseña"
                            color: Theme.textDim
                            font: psk.font
                        }
                        onAccepted: {
                            if (!text) return;
                            entry.modelData.connectWithPsk(text);
                            root.pskTarget = null;
                        }
                    }
                }
            }
        }
    }
}
