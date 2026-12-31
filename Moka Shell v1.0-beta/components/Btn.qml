import QtQuick
import qs.config

Rectangle {
    id: root
    property color base: Theme.clear
    property color hover: Theme.latte
    property real hoverScale: 1.12
    property real intro: 1
    readonly property alias hovered: area.containsMouse
    signal clicked(var mouse)

    radius: height / 2
    color: area.containsMouse ? hover : base
    scale: area.pressed ? 0.8 : area.containsMouse ? hoverScale : 1
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.18; epsilon: 0.001 } }

    transform: [
        Scale {
            origin.x: root.width / 2
            origin.y: root.height / 2
            xScale: 0.3 + 0.7 * root.intro
            yScale: xScale
        },
        Translate { y: 34 * (1 - root.intro) }
    ]
    function enter() { intro = 0; Qt.callLater(start) }
    function start() {
        const px = x + (parent?.x ?? 0)
        const py = y + (parent?.y ?? 0)
        wait.duration = Math.min(450, Math.max(0, px * 0.35 + py * 0.9))
        wave.restart()
    }
    onVisibleChanged: if (visible) enter()
    Component.onCompleted: enter()

    SequentialAnimation {
        id: wave
        PauseAnimation { id: wait }
        NumberAnimation {
            target: root; property: "intro"; to: 1; duration: 650
            easing.type: Easing.OutBack; easing.overshoot: 2.4
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => root.clicked(mouse)
    }
}
