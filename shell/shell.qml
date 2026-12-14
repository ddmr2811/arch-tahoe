//@ pragma UseQApplication
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

// Apps fijadas en pinned.json (ids de .desktop, en orden). Detrás, separadas
// por una raya, las apps abiertas que no están fijadas. Clic: enfoca la app
// (cada clic pasa a su siguiente ventana; las minimizadas vuelven al
// escritorio actual) o la abre si no está en marcha. Clic central: ventana
// nueva. Clic derecho: fijar o quitar el acceso. El primero abre el lanzador.
ShellRoot {
    id: root

    readonly property int iconSize: Theme.dockSize
    // Opcionales en Theme: eco quita ampliación y sombras; refraction y genie activan los efectos.
    readonly property bool eco: Theme.eco === true
    readonly property real zoom: eco ? 0 : 0.42   // cuánto crece el icono bajo el ratón
    readonly property int zoomReach: 130     // a qué distancia deja de notarse
    readonly property int pad: 6
    readonly property int bottomGap: 6
    property var launcherScreen: null
    readonly property string minimizedWs: "special:minimized"

    property var pinned: []

    FileView {
        id: pins
        property bool valid: false
        path: Quickshell.shellPath("pinned.json")
        atomicWrites: true
        blockWrites: true
        watchChanges: true
        onFileChanged: {
            valid = false;
            reload();
        }
        onLoaded: {
            valid = false;
            try {
                const ids = JSON.parse(text());
                if (!Array.isArray(ids) || !ids.every(id => typeof id === "string"))
                    throw new Error("Se esperaba una lista de aplicaciones");
                root.pinned = ids;
                valid = true;
            } catch (error) { console.warn("pinned.json:", error); }
        }
        onLoadFailed: error => {
            valid = false;
            console.warn("pinned.json no se pudo leer:", error);
        }
        onSaved: reload()
        onSaveFailed: error => {
            console.warn("pinned.json no se pudo guardar:", error);
            reload();
        }
    }

    function pinnedEntry(id) {
        return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id);
    }

    function setPinned(key, keep) {
        if (!pins.valid) return;
        const rest = pinned.filter(id => root.pinnedEntry(id)?.id !== key);
        const alreadyPinned = rest.length !== pinned.length;
        if (keep === alreadyPinned) return;
        pins.setText(JSON.stringify(keep ? pinned.concat(key) : rest) + "\n");
    }

    function entryFor(appId) {
        return appId ? DesktopEntries.heuristicLookup(appId) : null;
    }

    // Windows per app, keyed by desktop entry id (or the raw appId when the
    // window has no entry).
    readonly property var windowsByApp: {
        const map = Object.create(null);
        for (const toplevel of ToplevelManager.toplevels.values) {
            const entry = root.entryFor(toplevel.appId);
            const key = entry ? entry.id : (toplevel.appId || "");
            if (!key) continue;
            (map[key] = map[key] || []).push(toplevel);
        }
        return map;
    }

    readonly property var items: {
        const list = [{ "kind": "launcher", "key": "launcher" }];
        const seen = Object.create(null);
        // Touch the model so the list is rebuilt once the entries are scanned.
        const known = DesktopEntries.applications.values.length;
        for (const id of root.pinned) {
            const entry = root.pinnedEntry(id);
            if (!entry || seen[entry.id]) continue;
            seen[entry.id] = true;
            list.push({ "kind": "app", "key": entry.id, "entry": entry, "pinned": true });
        }
        const extra = [];
        for (const key in root.windowsByApp) {
            if (seen[key]) continue;
            seen[key] = true;
            extra.push({ "kind": "app", "key": key, "entry": root.entryFor(key) });
        }
        if (extra.length > 0) list.push({ "kind": "separator", "key": "separator" });
        return list.concat(extra);
    }

    function focusWindow(toplevel) {
        const match = Hyprland.toplevels.values.find(candidate => candidate.wayland === toplevel);
        if (!match || !match.address) { toplevel.activate(); return; }
        const sel = "address:0x" + String(match.address).replace(/^0x/, "");
        const commands = [];
        if (match.workspace && match.workspace.name === root.minimizedWs) {
            const ws = Hyprland.focusedMonitor && Hyprland.focusedMonitor.activeWorkspace
                ? Hyprland.focusedMonitor.activeWorkspace.id : "e+0";
            commands.push(`dispatch hl.dsp.window.move({ workspace = "${ws}", window = "${sel}" })`);
        }
        // Hyprland raises the focused window, so dispatch these in order.
        commands.push(`dispatch hl.dsp.focus({ window = "${sel}" })`, "dispatch hl.dsp.window.bring_to_top()");
        Quickshell.execDetached(["hyprctl", "--batch", commands.join(" ; ")]);
    }

    function activate(item, forceNew) {
        if (item.kind === "launcher") {
            root.launcherScreen = Hyprland.focusedMonitor?.name || Quickshell.screens[0].name;
            return;
        }
        const windows = root.windowsByApp[item.key] || [];
        if (windows.length === 0 || forceNew) {
            if (item.entry) item.entry.execute();
            return;
        }
        const current = windows.findIndex(toplevel => toplevel.activated);
        root.focusWindow(windows[(current + 1) % windows.length]);
    }

    Variants {
        model: Quickshell.screens
        Desktop {
            required property var modelData
            display: modelData
            opened: root.launcherScreen === modelData.name
            onToggle: root.launcherScreen = opened ? null : modelData.name
        }
    }

    // Centro del icono de la app en el Dock de esa pantalla, para el genie.
    function dockIconCenter(screenName, appId) {
        const dock = Array.prototype.find.call(docks.instances, d => d.screen?.name === screenName);
        if (!dock) return null;
        const entry = root.entryFor(appId);
        return dock.iconCenter(entry ? entry.id : appId);
    }

    GenieMinimize {
        enabled: Theme.genie === true
        minimizedWs: root.minimizedWs
        targetWidth: root.iconSize * 0.6
        targetFor: root.dockIconCenter
    }

    Variants {
        id: docks
        model: Quickshell.screens

        PanelWindow {
            id: dock
            required property var modelData
            screen: modelData

            anchors { bottom: true }
            // Limita la superficie a repintar. Reserva espacio para las cuatro miniaturas.
            readonly property int screenWidth: screen?.width ?? 1920
            implicitWidth: root.eco ? Math.min(screenWidth, Math.max(920, (root.iconSize + 4) * root.items.length + 300)) : screenWidth
            color: "transparent"
            implicitHeight: 288
            onVisibleChanged: if (!visible) tray.dismiss()
            // Una ventana maximizada solo afecta al escritorio visible de su pantalla.
            readonly property var monitor: Hyprland.monitors.values.find(m => m.name === dock.screen?.name)
            readonly property int dockHeight: root.iconSize + root.pad * 2 + root.bottomGap
            readonly property bool autoHide: monitor?.activeWorkspace?.hasFullscreen ?? false
            readonly property bool tucked: autoHide && !hover.hovered && !menu.visible
            property real slide: tucked ? dockHeight : 0
            Behavior on slide {
                NumberAnimation { duration: 190; easing.type: Easing.InOutCubic }
            }
            exclusionMode: ExclusionMode.Normal
            // Refracción opcional: muestrea una franja del fondo generado, capturada
            // solo al cargar o repintarse. Con ventana a pantalla completa no hay fondo
            // que refractar y queda el cristal normal.
            readonly property bool refraction: Theme.refraction === true && !autoHide && backdrop.ready && glass.ready

            function iconCenter(key) {
                const left = (dock.screenWidth - dock.width) / 2;
                const top = (dock.screen?.height ?? dock.height) - dock.height;
                for (let i = 0; i < slots.count; ++i) {
                    const slot = slots.itemAt(i);
                    if (slot && slot.modelData.key === key)
                        return Qt.point(left + row.x + slot.x + slot.width / 2, top + row.y + root.iconSize / 2);
                }
                return Qt.point(left + plate.x + plate.width / 2, top + plate.y + plate.height / 2);
            }
            // Al revelarse, se superpone sin volver a encoger la ventana.
            exclusiveZone: autoHide ? 0 : dockHeight
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "arch-tahoe-dock"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            MacMenu {
                id: menu
                anchor.window: dock
                anchor.rect.y: Math.round(row.y - root.zoom * root.iconSize - implicitHeight - 7)
                implicitWidth: 170

                function showFor(slot) {
                    if (!pins.valid || !slot.modelData.entry) return;
                    const key = slot.modelData.key;
                    const keep = !slot.modelData.pinned;
                    anchor.rect.x = Math.round(row.x + slot.x + (slot.width - implicitWidth) / 2);
                    items = [{ label: keep ? "Fijar en el Dock" : "Quitar del Dock",
                               run: () => root.setPinned(key, keep) }];
                    open();
                }
            }

            // Only the dock itself takes clicks; the rest of the strip (the
            // room the icons grow into) falls through to the windows.
            mask: Region {
                Region { item: hitbox }
                Region {
                    x: tray.x; y: tray.y
                    width: tray.visible ? tray.width : 0
                    height: tray.visible ? tray.height + 4 : 0
                }
            }

            WindowTray {
                id: tray
                z: 2
                y: parent.height - 94 - height
                groups: root.windowsByApp
                monitor: dock.monitor
                minimizedWs: root.minimizedWs
                onSelected: target => {
                    root.focusWindow(target);
                    dismiss();
                }
            }

            Item {
                id: hitbox
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: plate.width + 24
                height: dock.tucked ? 2 : dock.dockHeight + (hover.hovered ? root.iconSize * root.zoom + 8 : 0)
            }

            // On the window itself, not on the hitbox: the icons' own mouse
            // areas sit above the hitbox and would swallow its hover. The
            // input mask already limits this to the dock.
            HoverHandler {
                id: hover
                onHoveredChanged: if (!hovered) tray.dismiss()
            }

            Item {
                id: backdrop
                visible: false
                width: dock.screen?.width ?? dock.width
                height: Math.min(dock.screen?.height ?? dock.height, 200)
                readonly property bool ready: wallpaper.status === Loader.Ready && wallpaper.item?.available !== false
                onWidthChanged: strip.scheduleUpdate()
                onHeightChanged: strip.scheduleUpdate()
                Loader {
                    id: wallpaper
                    anchors.fill: parent
                    active: Theme.refraction && Quickshell.env("TAHOE_WALLPAPER") !== "keep"
                    sourceComponent: Wallpaper { fullHeight: dock.screen?.height ?? dock.height }
                    onLoaded: strip.scheduleUpdate()
                }
                Connections {
                    target: wallpaper.item
                    ignoreUnknownSignals: true
                    function onPainted() { strip.scheduleUpdate(); }
                }
            }
            ShaderEffectSource {
                id: strip
                readonly property real depth: backdrop.height
                visible: false
                live: false
                sourceItem: wallpaper.active ? backdrop : null
                textureSize: Qt.size(Math.max(1, Math.ceil(backdrop.width / 2)), Math.max(1, Math.ceil(depth / 2)))
            }

            // La sombra se retira con el Dock para dejar libre el borde inferior.
            RectangularShadow {
                visible: !root.eco
                anchors.fill: plate
                radius: plate.radius
                color: Theme.alpha(Theme.black, Theme.glassShadow * 0.8)
                blur: 18
                spread: -2
                offset.y: 3
                opacity: 1 - dock.slide / dock.dockHeight
            }

            GlassRefraction {
                id: glass
                anchors.fill: plate
                visible: wallpaper.status === Loader.Ready && !dock.autoHide
                source: wallpaper.status === Loader.Ready ? strip : null
                sourceArea: Qt.rect(0, dock.height - strip.depth, dock.width, strip.depth)
                radius: plate.radius
                rim: Theme.isLight ? 0.07 : 0.04
            }

            // macOS 26 Tahoe: cristal más limpio, un hilo de contorno por fuera,
            // filo especular que brilla arriba y rebota abajo, y reflejo interior.
            Rectangle {
                id: plate
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.bottomGap - dock.slide
                width: row.width + root.pad * 2
                height: root.iconSize + root.pad * 2
                radius: 22
                // Sin texto encima, se ve más fondo. Alfa mínimo 0.54 para el desenfoque.
                color: dock.refraction
                    ? Theme.alpha(Theme.glassFill, Theme.glassFill.a * 0.4)
                    : Theme.alpha(Theme.glassFill, Math.max(0.54, Theme.glassFill.a - 0.14))
                border.width: 1
                border.color: Theme.alpha(Theme.black, Theme.isLight ? 0.14 : 0.42)

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: plate.radius - 1
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.alpha(Theme.white, Theme.glassSheen + 0.16) }
                        GradientStop { position: 0.3; color: Theme.alpha(Theme.white, Theme.glassSheen * 0.6) }
                        GradientStop { position: 0.6; color: "transparent" }
                        GradientStop { position: 0.88; color: "transparent" }
                        GradientStop { position: 1; color: Theme.alpha(Theme.white, Theme.glassSheen * 0.5 + 0.03) }
                    }
                }

                Rectangle {
                    id: rimMask
                    anchors.fill: parent
                    anchors.margins: 1
                    visible: root.eco
                    layer.enabled: !root.eco
                    radius: plate.radius - 1
                    color: "transparent"
                    border.width: root.eco ? 1 : 1.5
                    border.color: root.eco ? Theme.glassRim : Theme.white
                }
                Rectangle {
                    anchors.fill: rimMask
                    visible: !root.eco
                    layer.enabled: !root.eco
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: rimMask
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1.0
                    }
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.alpha(Theme.white, Theme.isLight ? 0.95 : 0.6) }
                        GradientStop { position: 0.35; color: Theme.alpha(Theme.white, Theme.isLight ? 0.3 : 0.14) }
                        GradientStop { position: 0.75; color: Theme.alpha(Theme.white, Theme.isLight ? 0.2 : 0.06) }
                        GradientStop { position: 1; color: Theme.alpha(Theme.white, Theme.isLight ? 0.7 : 0.3) }
                    }
                }
            }

            Row {
                id: row
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: plate.bottom
                anchors.bottomMargin: root.pad
                spacing: 4

                Repeater {
                    id: slots
                    model: ScriptModel { values: root.items; objectProp: "key" }

                    Item {
                        id: slot
                        required property var modelData
                        readonly property bool separator: modelData.kind === "separator"
                        readonly property var windows: root.windowsByApp[modelData.key] || []
                        readonly property bool running: windows.length > 0
                        readonly property bool focused: windows.some(toplevel => toplevel.activated)

                        // Distance from the pointer to this slot's centre, in
                        // the row's coordinates; drives the magnification.
                        readonly property real factor: {
                            if (root.eco || !hover.hovered || slot.separator) return 0;
                            // Fija la ampliación al cruzar el hueco hacia una ventana.
                            const pointer = (tray.visible ? tray.center : hover.point.position.x) - row.x;
                            const distance = Math.abs(pointer - (slot.x + slot.width / 2));
                            const t = Math.max(0, 1 - distance / root.zoomReach);
                            return t * t * (3 - 2 * t);
                        }
                        readonly property real size: root.iconSize * (1 + root.zoom * factor)

                        width: separator ? 13 : size
                        height: root.iconSize
                        Behavior on width { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                        Rectangle {
                            visible: slot.separator
                            anchors.centerIn: parent
                            width: 1; height: root.iconSize - 10
                            color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.22)
                        }

                        Item {
                            id: tile
                            visible: !slot.separator
                            width: slot.width; height: slot.width
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            // A press dips the icon, like the Dock's bounce in miniature.
                            scale: press.pressed ? 0.9 : 1
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                            Rectangle {
                                visible: slot.modelData.kind === "launcher"
                                anchors.fill: parent
                                anchors.margins: parent.width * 0.05
                                radius: width * 0.235
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "#25c9ff" }
                                    GradientStop { position: 1; color: "#0e71de" }
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: "\uf303"; color: "white"
                                    font.family: Theme.symbols
                                    font.pixelSize: Math.round(parent.height * 0.63)
                                }
                            }
                            AppIcon {
                                id: icon
                                visible: slot.modelData.kind === "app"
                                anchors.fill: parent
                                anchors.margins: parent.width * 0.02
                                name: slot.modelData.entry?.icon || slot.modelData.key
                                label: slot.name
                                // Iconos con cuerpo: una sombra corta que también se retira con el Dock.
                                layer.enabled: !root.eco
                                layer.smooth: true
                                layer.effect: MultiEffect {
                                    shadowEnabled: true
                                    shadowColor: Theme.alpha(Theme.black, (Theme.isLight ? 0.3 : 0.5) * (1 - dock.slide / dock.dockHeight))
                                    blurMax: 12
                                    shadowBlur: 0.6
                                    shadowVerticalOffset: 1.5
                                }
                            }
                        }

                        // Un punto si hay una ventana, dos si hay varias.
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.bottom
                            anchors.topMargin: 1
                            spacing: 3
                            Repeater {
                                model: Math.min(2, slot.windows.length)
                                Rectangle {
                                    width: 4; height: 4; radius: 2
                                    color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, slot.focused ? 0.85 : 0.5)
                                }
                            }
                        }

                        readonly property string name: slot.modelData.kind === "launcher"
                            ? "Launchpad" : slot.modelData.entry?.name || slot.modelData.key
                        Timer {
                            id: dwell
                            interval: 420
                            onTriggered: {
                                if (dock.visible && area.containsMouse && !area.pressed && slot.running && !menu.visible)
                                    tray.show(slot.modelData.key, slot.name, String(icon.source), row.x + slot.x + slot.width / 2);
                            }
                        }

                        // Avoid repainting the entire layer for every crossed icon.
                        Timer {
                            id: labelDelay
                            interval: 180
                            onTriggered: slot.labelReady = true
                        }
                        property bool labelReady: false
                        Rectangle {
                            visible: !slot.separator && area.containsMouse && (!root.eco || slot.labelReady) && !menu.visible && !tray.visible
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: tile.top
                            anchors.bottomMargin: 10
                            width: Math.min(280, label.implicitWidth + 20); height: 26
                            radius: 7
                            color: Theme.alpha(Theme.isLight ? "#f2f2f4" : "#2a2a2c", 0.92)
                            border.width: 1
                            border.color: Theme.alpha(Theme.isLight ? Theme.black : Theme.white, 0.14)
                            Text {
                                id: label
                                anchors.centerIn: parent
                                width: parent.width - 20
                                text: slot.name + (slot.windows.length > 1 ? "  (" + slot.windows.length + ")" : "")
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                color: Theme.text
                                font.family: Theme.fontSans; font.pixelSize: 13
                            }
                        }

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            anchors.topMargin: -(slot.size - root.iconSize)
                            enabled: !slot.separator
                            hoverEnabled: true
                            onEntered: {
                                if (root.eco) labelDelay.restart()
                                if (tray.key !== slot.modelData.key) tray.dismiss();
                                if (slot.running && !tray.visible) dwell.restart();
                            }
                            onExited: { dwell.stop(); labelDelay.stop(); slot.labelReady = false }
                            onPressed: { dwell.stop(); tray.dismiss(); }
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) menu.showFor(slot);
                                else root.activate(slot.modelData, mouse.button === Qt.MiddleButton);
                            }
                            Item { id: press; property bool pressed: area.pressed }
                        }
                    }
                }
            }
        }
    }
}
