import QtQuick
import QtQuick.Layouts

// Ajustes gráficos del escritorio. Theme persiste cada cambio.
Item {
    id: root
    property bool detail: false
    signal openPage(string name)
    readonly property bool available: true
    property real dockDraft: -1
    readonly property int dockValue: dockDraft >= 0 ? Math.round(40 + dockDraft * 24) : Theme.dockSize
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 8

        Text {
            text: "Personalización"
            color: Theme.text
            font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold
        }
        GridLayout {
            Layout.fillWidth: true
            columns: 3
            rowSpacing: 8
            columnSpacing: 8
            CCChip {
                code: 0xF032A
                text: "Ahorro"
                active: Theme.eco
                onToggled: Theme.setOption("eco", !Theme.eco)
            }
            CCChip {
                code: 0xF058C
                text: Theme.effectsAvailable ? "Refracción" : "Refracción no disponible"
                enabled: Theme.effectsAvailable
                active: Theme.refraction && Theme.effectsAvailable
                onToggled: Theme.setOption("refraction", !Theme.refraction)
            }
            CCChip {
                code: 0xF0068
                text: "Efecto genio"
                enabled: Theme.effectsAvailable
                active: Theme.genie && Theme.effectsAvailable
                onToggled: Theme.setOption("genie", !Theme.genie)
            }
            CCChip {
                code: 0xF02E9
                text: "Fondo dinámico"
                active: Theme.dynamicWallpaper
                onToggled: Theme.setOption("dynamicWallpaper", !Theme.dynamicWallpaper)
            }
            CCChip {
                code: 0xF035C
                text: "Menús de app"
                active: Theme.appMenus
                onToggled: Theme.setOption("appMenus", !Theme.appMenus)
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            Text {
                Layout.fillWidth: true
                text: "Tamaño del Dock"
                color: Theme.textSoft
                font.family: Theme.fontSans; font.pixelSize: 12
            }
            Text {
                text: root.dockValue + " px"
                color: Theme.textDim
                font.family: Theme.fontSans; font.pixelSize: 12
            }
        }
        CCSlider {
            label: "Tamaño del Dock"
            code: 0xF10A9
            value: (Theme.dockSize - 40) / 24
            onMoved: value => root.dockDraft = value
            onCommitted: value => {
                root.dockDraft = -1;
                const size = Math.round(40 + value * 24);
                if (size !== Theme.dockSize) Theme.setOption("dockSize", size);
            }
        }
    }
}
