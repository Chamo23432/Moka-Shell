import QtQuick
import qs.config

Item {
    id: root
    property string title
    property string note
    property real intro: 1
    default property alias control: slot.data
    width: parent ? parent.width : 0
    height: 54
    opacity: intro
    transform: Translate { x: 90 * (1 - root.intro) }

    function enter() { intro = 0; Qt.callLater(start) }
    function start() {
        wait.duration = Math.min(600, Math.max(0, y * 0.9))
        wave.restart()
    }
    onVisibleChanged: if (visible) enter()
    Component.onCompleted: enter()

    SequentialAnimation {
        id: wave
        PauseAnimation { id: wait }
        NumberAnimation {
            target: root; property: "intro"; to: 1; duration: 650
            easing.type: Easing.OutBack; easing.overshoot: 2
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: root.width - slot.width - 16
        Label { width: parent.width; text: root.title; font.pixelSize: 14; font.weight: Font.DemiBold }
        Label { width: parent.width; text: root.note; visible: text !== ""; color: Theme.mocha; font.pixelSize: 11 }
    }
    Row {
        id: slot
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
}
