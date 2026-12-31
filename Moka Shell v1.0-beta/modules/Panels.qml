import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property string screenName
    readonly property bool here: Ui.screenName === screenName
    readonly property var mic: Pipewire.defaultAudioSource
    property int brightness: 50
    PwObjectTracker { objects: root.mic ? [root.mic] : [] }

    Process {
        id: query
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: root.brightness = parseInt(text.split(",")[3]) || 50 }
    }

    component Sheet: Rectangle {
        id: sheet
        property bool shown
        property bool fromLeft: false
        transform: Translate {
            x: sheet.shown ? 0 : sheet.fromLeft ? -120 : 120
            Behavior on x { Spring { duration: 520 } }
        }
        default property alias content: col.data
        width: 360
        height: Math.min(col.height + 32, root.height - Theme.barH - 20)
        x: fromLeft ? 10 : root.width - width - 10
        y: Theme.barH + (shown ? 8 : -30)
        radius: 28
        color: Theme.cream
        border.color: Theme.latte
        opacity: shown ? 1 : 0
        scale: shown ? 1 : 0.86
        transformOrigin: fromLeft ? Item.TopLeft : Item.TopRight
        visible: opacity > 0
        enabled: shown
        Behavior on y { Spring {} }
        Behavior on scale { Spring {} }
        Behavior on opacity { Anim { duration: 220 } }
        Behavior on height { Anim { duration: 300 } }
        MouseArea { anchors.fill: parent }
        Flickable {
            anchors.fill: parent
            anchors.margins: 16
            contentHeight: col.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column { id: col; width: 328; spacing: 8 }
        }
    }

    component Tile: Btn {
        id: tile
        property bool active
        property string glyph
        property string label
        width: 104; height: 68; radius: 22
        base: active ? Theme.accent : Theme.surface
        hover: active ? Theme.accent : Theme.latte
        Column {
            anchors.centerIn: parent
            spacing: 3
            Icon { anchors.horizontalCenter: parent.horizontalCenter; glyph: tile.glyph; color: tile.active ? Theme.onAccent : Theme.espresso }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: tile.label; font.pixelSize: 11; color: tile.active ? Theme.onAccent : Theme.espresso }
        }
    }

    Sheet {
        shown: root.here && Ui.mode === "quick"
        onShownChanged: if (shown) query.running = true

        Item {
            width: parent.width; height: 34
            Label { anchors.verticalCenter: parent.verticalCenter; text: "Quick panel"; font.pixelSize: 17; font.weight: Font.Bold }
            Row {
                anchors.right: parent.right
                spacing: 6
                Btn {
                    width: 34; height: 34; base: Theme.surface
                    onClicked: Ui.open("settings", root.screenName)
                    Icon { anchors.centerIn: parent; glyph: "settings"; size: 18 }
                }
                Btn {
                    width: 34; height: 34; base: Theme.surface
                    onClicked: Ui.open("power", root.screenName)
                    Icon { anchors.centerIn: parent; glyph: "power_settings_new"; size: 18 }
                }
            }
        }
        Grid {
            columns: 3
            spacing: 8
            Tile {
                glyph: "wifi"; label: System.network?.name ?? "Wi-Fi"; active: Networking.wifiEnabled
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }
            Tile {
                glyph: "bluetooth"; label: "Bluetooth"; active: System.bt?.enabled ?? false
                onClicked: if (System.bt) System.bt.enabled = !System.bt.enabled
            }
            Tile {
                glyph: "do_not_disturb_on"; label: "Do not disturb"; active: Notifs.dnd
                onClicked: Prefs.set("dnd", !Notifs.dnd)
            }
            Tile {
                glyph: "bedtime"; label: "Night light"; active: Prefs.get("night", false)
                onClicked: Prefs.set("night", !active)
            }
            Tile {
                glyph: "dark_mode"; label: "Dark"; active: Theme.dark
                onClicked: Prefs.set("theme", Theme.dark ? "light" : "dark")
            }
            Tile {
                glyph: "volume_off"; label: "Mute"; active: System.muted
                onClicked: if (System.sink?.audio) System.sink.audio.muted = !System.muted
            }
            Tile {
                glyph: "mic_off"; label: "Mic off"; active: root.mic?.audio?.muted ?? false
                onClicked: if (root.mic?.audio) root.mic.audio.muted = !active
            }
            Tile {
                glyph: "notifications"; label: Notifs.list.length + " new"
                onClicked: Ui.open("notifs", root.screenName)
            }
            Tile { glyph: "lock"; label: "Lock"; onClicked: Lock.lock() }
        }
        Row {
            spacing: 12
            Icon { glyph: "volume_up" }
            Slide { width: 296; value: System.volume; onMoved: v => System.setVolume(v) }
        }
        Row {
            spacing: 12
            Icon { glyph: "brightness_high" }
            Slide {
                width: 296; from: 5; to: 100; step: 1; value: root.brightness
                onPicked: v => {
                    root.brightness = v
                    Quickshell.execDetached(["brightnessctl", "set", v + "%"])
                }
            }
        }
    }

    Sheet {
        shown: root.here && Ui.mode === "notifs"
        fromLeft: true
        Item {
            width: parent.width; height: 30
            Label { anchors.verticalCenter: parent.verticalCenter; text: "Notifications"; font.pixelSize: 17; font.weight: Font.Bold }
            Btn {
                anchors.right: parent.right
                width: 80; height: 30; base: Theme.surface
                onClicked: Notifs.clear()
                Label { anchors.centerIn: parent; text: "Clear all" }
            }
        }
        Label { visible: Notifs.list.length === 0; text: "You're all caught up" }
        Repeater {
            model: Notifs.list
            NotifCard {
                required property var modelData
                required property int index
                width: 328
                note: modelData
                delay: index * 80
            }
        }
    }

    Sheet {
        width: 360
        shown: root.here && Ui.mode === "power"
        Label { text: "Power"; font.pixelSize: 17; font.weight: Font.Bold }
        PowerList { width: parent.width }
    }
}
