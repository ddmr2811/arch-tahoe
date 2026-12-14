import QtQuick

// Glifo de la fuente de símbolos por punto de código.
Text {
    property int code: 0
    text: code ? String.fromCodePoint(code) : ""
    textFormat: Text.PlainText
    font.family: Theme.symbols
    font.pixelSize: 15
    color: Theme.text
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
