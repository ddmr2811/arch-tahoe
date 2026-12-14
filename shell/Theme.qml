pragma Singleton
import QtQuick
import Quickshell

Singleton {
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
