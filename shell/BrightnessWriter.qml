pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Sobrevive al cierre del panel. Una sola escritura en curso por pantalla integrada.
Singleton {
    id: writer
    property var pending: null

    function request(device, value) {
        if (!device) return
        pending = ["brightnessctl", "-q", "-d", device, "set", Math.max(1, Math.round(value * 100)) + "%"]
        flush()
    }

    function flush() {
        if (!pending || process.running || throttle.running) return
        process.command = pending
        pending = null
        throttle.start()
        process.running = true
    }

    Timer { id: throttle; interval: 50; onTriggered: writer.flush() }
    Process {
        id: process
        onRunningChanged: if (!running) Qt.callLater(writer.flush)
    }
}
