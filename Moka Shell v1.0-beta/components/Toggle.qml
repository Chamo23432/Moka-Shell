import QtQuick
import qs.config

Rectangle {
    id: root
    property bool checked
    signal toggled()
    width: 44
    height: 24
    radius: 12
    color: checked ? Theme.accent : Theme.latte
    Behavior on color { ColorAnimation { duration: Theme.fast } }

    Rectangle {
        width: 18; height: 18; radius: 9; y: 3
        x: root.checked ? 23 : 3
        color: Theme.surface
        Behavior on x { Anim { duration: 260 } }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
