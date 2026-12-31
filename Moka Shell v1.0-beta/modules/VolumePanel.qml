import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    width: 288
    spacing: 12
    Label { text: "Volume  " + Math.round(System.volume * 100) + "%"; font.pixelSize: 16; font.weight: Font.Bold }

    Item {
        width: parent.width; height: 24
        Rectangle {
            width: parent.width; height: 8; radius: 4; y: 8
            color: Theme.latte
            Rectangle {
                width: parent.width * Math.min(1, System.volume)
                height: 8; radius: 4
                color: Theme.mocha
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => System.setVolume(mouse.x / width)
            onPositionChanged: mouse => System.setVolume(mouse.x / width)
        }
    }

    ListRow {
        width: parent.width
        glyph: System.muted ? "volume_off" : "volume_up"
        title: System.muted ? "Unmute" : "Mute"
        onClicked: if (System.sink?.audio) System.sink.audio.muted = !System.muted
    }
}
