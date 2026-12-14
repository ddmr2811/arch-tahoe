import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Brillo de la pantalla integrada con brightnessctl. Se lee una vez al abrir;
// al arrastrar, se escribe como mucho cada 50 ms. Sin retroiluminación, no aparece.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    property bool available: false
    property string device: ""
    property real level: 0
    property real pending: -1
    implicitHeight: column.implicitHeight

    function request(value) {
        level = value;
        pending = value;
        if (!throttle.running) flush();
    }
    Component.onDestruction: flush(true)

    function flush(closing = false) {
        if (pending < 0 || !device) return;
        const percent = Math.max(1, Math.round(pending * 100));
        pending = -1;
        Quickshell.execDetached(["brightnessctl", "-q", "-d", device, "set", percent + "%"]);
        if (!closing) throttle.restart();
    }

    Timer { id: throttle; interval: 50; onTriggered: root.flush() }

    Process {
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split("\n")[0].split(",");
                const max = Number(fields[4]);
                if (fields.length < 5 || !(max > 0)) return;
                root.device = fields[0];
                root.level = Number(fields[2]) / max;
                root.available = true;
            }
        }
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 8
        Text {
            text: "Pantalla"
            color: Theme.text
            font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold
        }
        CCSlider {
            label: "Brillo"
            code: 0xF00DF
            value: root.level
            onMoved: value => root.request(value)
        }
    }
}
