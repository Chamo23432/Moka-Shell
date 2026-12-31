import QtQuick

SequentialAnimation {
    id: root
    property Item target
    property int delay: 0
    PropertyAction { target: root.target; property: "opacity"; value: 0 }
    PauseAnimation { duration: root.delay }
    ParallelAnimation {
        NumberAnimation { target: root.target; property: "opacity"; from: 0; to: 1; duration: 220 }
        NumberAnimation {
            target: root.target; property: "scale"; from: 0.3; to: 1; duration: 560
            easing.type: Easing.OutBack; easing.overshoot: 2.4
        }
    }
}
