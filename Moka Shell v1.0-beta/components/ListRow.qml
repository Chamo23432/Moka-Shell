import QtQuick
import qs.config

Btn {
    id: root
    property string glyph
    property string title
    property string note
    height: 40
    hoverScale: 1.02
    radius: 12

    Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; glyph: root.glyph }
    Label {
        x: 40
        width: root.width - 140
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.note
        color: Theme.mocha
        font.pixelSize: 11
    }
}
