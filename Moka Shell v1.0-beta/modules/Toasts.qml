import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; left: true }
    margins { top: Theme.barH + 8 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 390
    implicitHeight: Math.max(1, card.height + 16)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    readonly property bool up: Notifs.toast !== null && Hypr.focusedScreen() === screen.name
        && Ui.mode !== "notifs"
    property var last: null
    property real reveal: up ? 1 : 0
    Behavior on reveal { Spring { overshoot: 2; duration: 600 } }
    visible: up || reveal > 0.01

    Connections {
        target: Notifs
        function onToastChanged() {
            if (!Notifs.toast) return
            win.last = Notifs.toast
            card.play()
            drain.restart()
        }
    }

    NotifCard {
        id: card
        width: 350
        x: 10 - (1 - win.reveal) * 390
        rotation: (1 - win.reveal) * -8
        note: Notifs.list.includes(win.last) ? win.last : null

        Rectangle {
            x: 18
            y: parent.height - 5
            height: 3; radius: 2
            color: Theme.accent
            NumberAnimation on width { id: drain; from: 314; to: 0; duration: 5000 }
        }
    }
}
