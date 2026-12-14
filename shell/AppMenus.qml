import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

Row {
    id: menus
    property var openPopup: null
    readonly property string app: ToplevelManager.activeToplevel?.appId?.toLowerCase() || ""

    // Build on open. The popup may acquire focus before the command runs.
    function commands(title, appId, window) {
        const address = String(window.address).replace(/^0x/, "")
        if (!/^[0-9a-f]+$/i.test(address)) return []
        const selector = 'window = "address:0x' + address + '"'
        function dispatch(action) {
            return () => {
                if (!Hyprland.toplevels.values.includes(window)) return
                Quickshell.execDetached(["hyprctl", "--batch",
                    "dispatch hl.dsp.focus({ " + selector + " }) ; dispatch " + action])
            }
        }
        const terminal = /kitty|alacritty|foot|konsole|wezterm|terminal/.test(appId)
        const browser = /helium|chrom|brave|vivaldi|firefox|zen-browser/.test(appId)
        const editor = /(^|\.)(code|codium|kate|gedit|mousepad|texteditor)$/.test(appId)
        function key(label, letter, mods = "CTRL") {
            return { label, hint: mods.replace("CTRL","Ctrl").replace(" SHIFT","+Shift") + "+" + letter,
                run: dispatch('hl.dsp.send_shortcut({ mods = "' + mods + '", key = "' + letter + '", ' + selector + ' })') }
        }
        if (title === "Ventana") return [
            { label: "Maximizar o restaurar", run: dispatch('hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle", ' + selector + ' })') },
            { label: "Flotante o mosaico", run: dispatch('hl.dsp.window.float({ action = "toggle", ' + selector + ' })') },
            { label: "Minimizar", run: dispatch('hl.dsp.window.move({ workspace = "special:minimized", follow = false, ' + selector + ' })') }
        ]
        if (title === "Edición") {
            const mods = terminal ? "CTRL SHIFT" : "CTRL"
            const clipboard = [key("Copiar", "C", mods), key("Pegar", "V", mods)]
            return terminal ? clipboard : [key("Deshacer", "Z"), key("Cortar", "X"), ...clipboard,
                                          key("Seleccionar todo", "A"), key("Buscar…", "F")]
        }
        if (terminal) return [key("Nueva ventana", "N", "CTRL SHIFT"), key("Nueva pestaña", "T", "CTRL SHIFT")]
        if (browser) return [key("Nueva ventana","N"), key("Nueva pestaña","T"), key("Reabrir pestaña","T","CTRL SHIFT"),
                             key("Ir a dirección","L"), key("Recargar","R")]
        if (editor) return [key("Nuevo archivo","N"), key("Abrir…","O"), key("Guardar","S"), key("Guardar como…","S","CTRL SHIFT")]
        return [key("Nueva ventana","N"), key("Abrir…","O"), key("Imprimir…","P")]
    }

    Repeater {
        model: ["Archivo", "Edición", "Ventana"]
        Rectangle {
            id: button
            required property string modelData
            width: caption.implicitWidth + 18
            height: 24
            y: 2
            radius: 6
            color: popup.visible || mouse.containsMouse ? Theme.alpha(Theme.text, 0.13) : "transparent"
            Text {
                id: caption
                anchors.centerIn: parent
                text: button.modelData; color: Theme.text
                font.family: Theme.fontSans; font.pixelSize: 14
            }
            MacMenu {
                id: popup
                anchor.item: button
                onVisibleChanged: {
                    if (visible) menus.openPopup = popup
                    else if (menus.openPopup === popup) menus.openPopup = null
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    const active = Hyprland.activeToplevel
                    if (!active) return
                    popup.items = menus.commands(button.modelData, menus.app, active)
                    if (popup.items.length) popup.open()
                }
            }
        }
    }
}
