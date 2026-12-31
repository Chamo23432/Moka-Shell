import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root
    property bool shown
    property int activeId
    property string screenName
    readonly property var apps: Apps.list(Store.pins[activeId] || [])

    spacing: 22
    opacity: shown ? 1 : 0
    visible: opacity > 0
    enabled: shown
    Behavior on opacity { Anim { duration: 280 } }

    Grid {
        anchors.horizontalCenter: parent.horizontalCenter
        columns: Math.max(1, Math.min(8, root.apps.length))
        spacing: 18
        Repeater {
            model: root.apps
            Btn {
                id: tile
                required property var modelData
                required property int index
                width: 72; height: 72; radius: 20
                base: Theme.surface
                opacity: 0
                onClicked: mouse => mouse.button === Qt.RightButton
                    ? Store.togglePin(root.activeId, tile.modelData) : Apps.launch(tile.modelData)

                transform: Translate { id: shift; y: 34 }
                SequentialAnimation {
                    running: true
                    PauseAnimation { duration: tile.index * 40 }
                    ParallelAnimation {
                        Anim { target: tile; property: "opacity"; to: 1 }
                        Spring { target: shift; property: "y"; to: 0; overshoot: 2.5 }
                    }
                }
                AppIcon { anchors.centerIn: parent; entry: tile.modelData; size: 38 }
            }
        }
    }

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.apps.length === 0
        text: "Right-click an app in All Apps to pin it here"
    }

    Btn {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 200; height: 46
        base: Theme.surface
        onClicked: Ui.open("apps", root.screenName)
        Row {
            anchors.centerIn: parent
            spacing: 10
            Icon { glyph: "apps" }
            Label { text: "Show All Apps"; anchors.verticalCenter: parent.verticalCenter }
        }
    }
}
