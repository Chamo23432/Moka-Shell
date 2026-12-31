import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barH
    color: Theme.cream
    WlrLayershell.namespace: "moka-bar"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    component Indicator: Btn {
        property string mode
        property string glyph
        width: 32
        height: 30
        onClicked: Ui.toggle(mode, bar.screen.name)
        Icon { anchors.centerIn: parent; glyph: parent.glyph; size: 19 }
    }

    Row {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Btn {
            width: 32; height: 32
            onClicked: Ui.toggle("apps", bar.screen.name)
            Bean {
                anchors.centerIn: parent
                rotation: parent.hovered ? 400 : 40
                Behavior on rotation { Spring { duration: 800 } }
            }
        }
        Repeater {
            model: Apps.list(Store.barPins)
            Btn {
                id: pin
                required property var modelData
                width: 32; height: 32
                onClicked: mouse => mouse.button === Qt.RightButton
                    ? Store.toggleBar(pin.modelData) : Apps.launch(pin.modelData)
                AppIcon { anchors.centerIn: parent; entry: pin.modelData; size: 20 }
            }
        }
        Indicator {
            mode: "calendar"
            glyph: "calendar_month"
        }
        Btn {
            width: 32; height: 30
            onClicked: Ui.toggle("notifs", bar.screen.name)
            Icon {
                id: bell
                anchors.centerIn: parent
                glyph: Notifs.dnd ? "notifications_off" : "notifications"
                size: 19
                transformOrigin: Item.Top
            }
            Rectangle {
                x: 19; y: 3; width: 9; height: 9; radius: 5
                color: Theme.accent
                scale: Notifs.list.length ? 1 : 0
                Behavior on scale { Spring {} }
            }
            SequentialAnimation {
                id: ring
                loops: 2
                NumberAnimation { target: bell; property: "rotation"; to: 28; duration: 80 }
                NumberAnimation { target: bell; property: "rotation"; to: -24; duration: 110 }
                NumberAnimation { target: bell; property: "rotation"; to: 0; duration: 200; easing.type: Easing.OutBack }
            }
            Connections {
                target: Notifs
                function onLatestChanged() { if (Notifs.latest) ring.restart() }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Indicator {
            mode: "settings"
            glyph: "settings"
        }
        Indicator {
            mode: "wifi"
            glyph: System.network ? "wifi" : "wifi_off"
        }
        Indicator {
            mode: "bt"
            glyph: !System.bt?.enabled ? "bluetooth_disabled"
                : System.btConnected ? "bluetooth_connected" : "bluetooth"
        }
        Indicator {
            mode: "volume"
            glyph: System.muted || System.volume === 0 ? "volume_off" : "volume_up"
        }
        Btn {
            visible: System.hasBattery
            width: battery.width + 14
            height: 30
            onClicked: Ui.toggle("battery", bar.screen.name)
            Row {
                id: battery
                anchors.centerIn: parent
                spacing: 3
                Icon { glyph: System.charging ? "battery_charging_full" : "battery_full"; size: 18 }
                Label { text: System.percent + "%"; anchors.verticalCenter: parent.verticalCenter }
            }
        }
        Label {
            id: time
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 8
            rightPadding: 8
            text: Qt.formatDateTime(clock.date, "ddd d MMM   h:mm AP")
            font.weight: Font.DemiBold
        }
        Indicator {
            mode: "quick"
            glyph: "tune"
        }
    }
}
