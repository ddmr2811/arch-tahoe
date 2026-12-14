pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: theme
    readonly property bool effectsAvailable: Quickshell.env("TAHOE_EFFECTS") === "1"
    readonly property var defaults: ({ eco: true, refraction: false, genie: false,
        appMenus: true, dynamicWallpaper: false, dockSize: 50 })
    property var prefs: defaults
    readonly property bool eco: prefs.eco
    readonly property bool refraction: !eco && effectsAvailable && prefs.refraction
    readonly property bool genie: !eco && effectsAvailable && prefs.genie
    readonly property bool appMenus: prefs.appMenus
    readonly property bool dynamicWallpaper: prefs.dynamicWallpaper
    readonly property int dockSize: prefs.dockSize

    function valid(key, value) {
        if (key === "dockSize") return Number.isInteger(value) && value >= 40 && value <= 64
        return typeof defaults[key] === "boolean" && typeof value === "boolean"
    }
    function setOption(key, value) {
        if (!valid(key, value) || !settings.ready) return
        const next = Object.assign({}, prefs)
        next[key] = value
        if ((key === "refraction" || key === "genie") && value) next.eco = false
        if (key === "eco" && value) next.genie = next.refraction = false
        prefs = next
        save.restart()
    }
    Timer {
        id: save
        interval: 180
        onTriggered: settings.setText(JSON.stringify(theme.prefs, null, 2) + "\n")
    }
    FileView {
        id: settings
        property bool ready: false
        path: Quickshell.shellPath("preferences.json")
        atomicWrites: true
        blockWrites: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text())
                const options = Object.assign({}, theme.defaults)
                for (const key of Object.keys(theme.defaults))
                    if (theme.valid(key, data[key])) options[key] = data[key]
                theme.prefs = options
                ready = true
            } catch (e) { console.warn("Revisa preferences.json", e) }
        }
        onSaveFailed: error => console.warn("No se pudieron guardar los ajustes", error)
    }
    readonly property bool isLight: Quickshell.env("TAHOE_MODE") === "MacLight"
    readonly property string fontSans: "Adwaita Sans"
    readonly property string symbols: "JetBrainsMono Nerd Font"
    readonly property color black: "black"
    readonly property color white: "white"
    readonly property color text: isLight ? "#1d1d1f" : "#f5f5f7"
    readonly property color textSoft: isLight ? "#333336" : "#e2e2e5"
    readonly property color textDim: isLight ? "#47474b" : "#c5c5ce"
    readonly property color accent: "#0069da"
    readonly property color accentText: isLight ? "#004bb8" : "#badeff"
    readonly property color glassFill: isLight ? alpha("#f9f9fa", 0.74) : alpha("#1b1b1b", 0.62)
    readonly property color glassRim: alpha(white, isLight ? 0.95 : 0.22)
    readonly property real glassSheen: isLight ? 0.16 : 0.05
    readonly property real glassShadow: isLight ? 0.13 : 0.3
    readonly property color control: alpha(white, isLight ? 0.58 : 0.09)
    readonly property color controlHover: alpha(white, isLight ? 0.86 : 0.15)
    readonly property color controlPressed: isLight ? alpha(black, 0.08) : alpha(white, 0.05)
    readonly property color controlEdge: isLight ? alpha(black, 0.09) : alpha(white, 0.1)
    function alpha(c: color, opacity: real): color {
        return Qt.rgba(c.r, c.g, c.b, opacity)
    }
}
