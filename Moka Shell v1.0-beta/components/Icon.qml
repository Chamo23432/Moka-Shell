import QtQuick
import qs.config

Text {
    property string glyph
    property real size: 20
    text: glyph
    color: Theme.espresso
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ "FILL": 1 })
}
