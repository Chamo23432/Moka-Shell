import QtQuick
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property string screenName
    property int activeId
    readonly property var files: ({
        wifi: "WifiPanel.qml", bt: "BtPanel.qml", volume: "VolumePanel.qml",
        battery: "BatteryPanel.qml", calendar: "CalendarPanel.qml", edit: "EditorPanel.qml"
    })
    readonly property bool shown: Ui.screenName === screenName && files[Ui.mode] !== undefined
    property string kind: ""

    Connections {
        target: Ui
        function onModeChanged() { if (root.files[Ui.mode]) root.kind = Ui.mode }
        function onScreenNameChanged() { if (root.files[Ui.mode]) root.kind = Ui.mode }
    }

    Rectangle {
        id: card
        width: 320
        height: (loader.item?.implicitHeight ?? 0) + 32
        x: root.kind === "edit" ? (root.width - width) / 2
            : root.kind === "calendar" ? 10 : root.width - width - 10
        y: Theme.barH + (root.shown ? 8 : -8)
        radius: 22
        color: Theme.cream
        border.color: Theme.latte
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.9
        transformOrigin: root.kind === "edit" ? Item.Top
            : root.kind === "calendar" ? Item.TopLeft : Item.TopRight
        visible: opacity > 0
        clip: true
        Behavior on y { Anim {} }
        Behavior on opacity { Anim { duration: 240 } }
        Behavior on scale { Spring {} }
        Behavior on height { Anim { duration: 320 } }

        MouseArea { anchors.fill: parent }
        Loader {
            id: loader
            x: 16; y: 16
            width: 288
            active: root.shown || card.visible
            source: root.files[root.kind] ?? ""
        }
    }
}
