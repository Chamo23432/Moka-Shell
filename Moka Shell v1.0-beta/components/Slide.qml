import QtQuick
import qs.config

Item {
    id: root
    property real from: 0
    property real to: 1
    property real step: 0.01
    property real value
    property real local
    property bool dragging: false
    signal moved(real v)
    signal picked(real v)
    readonly property real shown: dragging ? local : value
    readonly property real pos: Math.max(0, Math.min(1, (shown - from) / (to - from))) * grow
    width: 200
    height: 24
    property real grow: 1
    onVisibleChanged: if (visible) fill.restart()
    NumberAnimation {
        id: fill
        target: root; property: "grow"; from: 0; to: 1; duration: 900
        easing.type: Easing.OutBack
    }

    function at(x) {
        const v = from + Math.max(0, Math.min(1, x / width)) * (to - from)
        return Number((Math.round(v / step) * step).toFixed(2))
    }

    Rectangle {
        y: 9; width: parent.width; height: 6; radius: 3
        color: Theme.latte
        Rectangle { width: parent.width * root.pos; height: 6; radius: 3; color: Theme.accent }
    }
    Rectangle {
        x: root.pos * (root.width - width)
        y: 4; width: 16; height: 16; radius: 8
        color: Theme.accent
        scale: area.pressed ? 1.35 : 1
        Behavior on scale { SpringAnimation { spring: 5; damping: 0.25; epsilon: 0.001 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => { root.local = root.at(mouse.x); root.dragging = true; root.moved(root.local) }
        onPositionChanged: mouse => { root.local = root.at(mouse.x); root.moved(root.local) }
        onReleased: { root.picked(root.local); root.dragging = false }
        onCanceled: root.dragging = false
    }
}
