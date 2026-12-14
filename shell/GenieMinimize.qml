import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Minimizar con efecto genie. `qs ipc call genie minimize` minimiza la ventana
// activa: copia su contenido una sola vez, la manda al escritorio especial y
// anima la copia hacia su icono del Dock. Cualquier fallo o espera excesiva
// minimiza igualmente la ventana sin animación; la copia vive solo en memoria
// y se libera al terminar.
Scope {
    id: genie

    property bool enabled: false
    property string minimizedWs: "special:minimized"
    property int duration: 480
    property real targetWidth: 30
    // function(screenName, windowClass) -> Qt.point en coordenadas de pantalla o null.
    property var targetFor: null

    property string phase: "idle"
    property string address: ""
    property bool moved: false
    property var targetScreen: null
    property var toplevel: null
    property rect startRect: Qt.rect(0, 0, 1, 1)
    property point endPoint: Qt.point(0, 0)

    IpcHandler {
        target: "genie"
        function minimize(): void { genie.minimize(); }
    }

    function dispatchMinimize(addr) {
        const window = /^0x[0-9a-fA-F]+$/.test(addr) ? `, window = "address:${addr}"` : "";
        Quickshell.execDetached(["hyprctl", "dispatch",
            `hl.dsp.window.move({ workspace = "${genie.minimizedWs}", follow = false${window} })`]);
    }

    function minimize() {
        if (!genie.enabled || genie.phase !== "idle" || effect.status === ShaderEffect.Error) {
            genie.dispatchMinimize("");
            return;
        }
        genie.phase = "query";
        genie.address = "";
        genie.moved = false;
        guard.restart();
        query.running = true;
    }

    function fail() {
        if (!genie.moved) genie.dispatchMinimize(genie.address);
        genie.finish();
    }

    function finish() {
        guard.stop();
        captureWait.stop();
        handoff.stop();
        motion.stop();
        query.running = false;
        effect.progress = 0;
        genie.moved = true;
        genie.toplevel = null;
        genie.phase = "idle";
    }

    function begin(text) {
        if (genie.phase !== "query") return;
        let info = null;
        try { info = JSON.parse(text); } catch (error) {}
        const addr = typeof info?.address === "string" && /^0x[0-9a-fA-F]+$/.test(info.address) ? info.address : "";
        if (!addr) return genie.fail();
        genie.address = addr;
        if (info.workspace?.name === genie.minimizedWs) return genie.finish();

        const bare = addr.replace(/^0x/, "").toLowerCase();
        const handle = Hyprland.toplevels.values.find(t => String(t.address).replace(/^0x/, "").toLowerCase() === bare);
        const monitor = Hyprland.monitors.values.find(m => m.id === info.monitor);
        const screen = Array.prototype.find.call(Quickshell.screens, s => s.name === monitor?.name);
        const at = info.at, size = info.size;
        if (!handle?.wayland || !screen || !Array.isArray(at) || !Array.isArray(size) || size[0] < 1 || size[1] < 1)
            return genie.fail();

        genie.startRect = Qt.rect(at[0] - screen.x, at[1] - screen.y, size[0], size[1]);
        const point = typeof genie.targetFor === "function" ? genie.targetFor(screen.name, info.class || "") : null;
        genie.endPoint = point || Qt.point(screen.width / 2, screen.height - 34);
        genie.targetScreen = screen;
        genie.toplevel = handle.wayland;
        genie.phase = "capture";
        captureWait.restart();
    }

    function captured() {
        if (genie.phase !== "capture") return;
        captureWait.stop();
        genie.phase = "animate";
        handoff.restart();
    }

    Process {
        id: query
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector { onStreamFinished: genie.begin(text) }
        onExited: code => { if (code !== 0 && genie.phase === "query") genie.fail(); }
    }

    // Sin copia a tiempo, se minimiza sin animación.
    Timer { id: captureWait; interval: 450; onTriggered: genie.fail() }
    // Deja que la copia llegue a pantalla antes de retirar la ventana real.
    Timer {
        id: handoff
        interval: 34
        onTriggered: {
            genie.dispatchMinimize(genie.address);
            genie.moved = true;
            motion.restart();
        }
    }
    // Pase lo que pase, la ventana acaba minimizada y la copia se libera.
    Timer { id: guard; interval: 2500; onTriggered: genie.fail() }

    PanelWindow {
        id: overlay
        screen: genie.targetScreen
        visible: genie.targetScreen !== null && (genie.phase === "capture" || genie.phase === "animate")
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "arch-tahoe-genie"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Loader {
            id: copy
            active: overlay.visible && genie.toplevel !== null
            x: genie.startRect.x
            y: genie.startRect.y
            width: genie.startRect.width
            height: genie.startRect.height
            sourceComponent: ScreencopyView {
                id: view
                captureSource: genie.toplevel
                live: false
                paintCursor: false
                onHasContentChanged: if (hasContent) genie.captured()
                Component.onCompleted: captureFrame()
                // Reintento acotado por captureWait, por si el primer intento llega antes del búfer.
                Timer {
                    interval: 90
                    repeat: true
                    running: genie.phase === "capture" && !view.hasContent
                    onTriggered: view.captureFrame()
                }
            }
        }

        ShaderEffectSource {
            id: copyTexture
            sourceItem: copy.item
            hideSource: true
            visible: false
        }

        ShaderEffect {
            id: effect
            anchors.fill: parent
            visible: genie.phase === "animate"
            property var source: copyTexture
            property rect startRect: genie.startRect
            property rect endRect: Qt.rect(genie.endPoint.x, genie.endPoint.y, genie.targetWidth, 0)
            property real progress: 0
            opacity: progress < 0.8 ? 1 : Math.max(0, (1 - progress) / 0.2)
            mesh: GridMesh { resolution: Qt.size(1, 48) }
            vertexShader: genie.enabled ? Qt.resolvedUrl("shaders/genie.vert.qsb") : ""
            fragmentShader: genie.enabled ? Qt.resolvedUrl("shaders/genie.frag.qsb") : ""
            onStatusChanged: if (status === ShaderEffect.Error) {
                console.warn("GenieMinimize:", log);
                if (genie.phase !== "idle") genie.fail();
            }
        }

        NumberAnimation {
            id: motion
            target: effect
            property: "progress"
            from: 0
            to: 1
            duration: genie.duration
            easing.type: Easing.InOutSine
            onFinished: genie.finish()
        }
    }
}
