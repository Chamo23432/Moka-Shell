import QtQuick
import Quickshell.Networking
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property string screenName
    readonly property bool here: Ui.screenName === screenName

    component Card: Rectangle {
        property bool shown
        radius: 22
        color: Theme.cream
        border.color: Theme.latte
        opacity: shown ? 1 : 0
        scale: shown ? 1 : 0.8
        visible: opacity > 0
        enabled: shown
        Behavior on scale { Spring {} }
        Behavior on opacity { Anim { duration: 200 } }
        MouseArea { anchors.fill: parent }
    }
    component Dot: Btn {
        property bool active
        property string glyph
        width: 40; height: 40
        base: active ? Theme.accent : Theme.surface
        hover: active ? Theme.accent : Theme.latte
        Icon { anchors.centerIn: parent; glyph: parent.glyph; size: 18; color: parent.active ? Theme.onAccent : Theme.espresso }
    }

    Card {
        shown: root.here && Ui.mode === "menu"
        width: 220
        height: menu.height + 20
        x: Math.min(Ui.menuX, root.width - width - 8)
        y: Math.min(Ui.menuY, root.height - height - 8)
        transformOrigin: Item.TopLeft

        Column {
            id: menu
            x: 10; y: 10
            width: 200
            spacing: 4
            ListRow { width: parent.width; glyph: "widgets"; title: "Widgets"; onClicked: Ui.open("widgets", root.screenName) }
            ListRow {
                width: parent.width; glyph: "wallpaper"; title: "Wallpaper"
                onClicked: { Ui.page = 0; Ui.open("settings", root.screenName) }
            }
            ListRow { width: parent.width; glyph: "settings"; title: "Settings"; onClicked: Ui.open("settings", root.screenName) }
            ListRow { width: parent.width; glyph: "lock"; title: "Lock"; onClicked: Lock.lock() }
            Row {
                spacing: 13
                topPadding: 4
                Dot { glyph: "wifi"; active: Networking.wifiEnabled; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
                Dot { glyph: "bluetooth"; active: System.bt?.enabled ?? false; onClicked: if (System.bt) System.bt.enabled = !System.bt.enabled }
                Dot { glyph: "bedtime"; active: Prefs.get("night", false); onClicked: Prefs.set("night", !active) }
                Dot { glyph: "dark_mode"; active: Theme.dark; onClicked: Prefs.set("theme", Theme.dark ? "light" : "dark") }
            }
        }
    }

    Card {
        shown: root.here && Ui.mode === "widgets"
        width: 560
        height: gallery.height + 40
        anchors.centerIn: parent

        Column {
            id: gallery
            x: 20; y: 20
            width: 520
            spacing: 12
            Label { text: "Widgets (click to add, drag to move, right-click to remove)"; font.weight: Font.Bold }
            Grid {
                columns: 5
                spacing: 10
                Repeater {
                    model: Desk.catalogue
                    Btn {
                        id: entry
                        required property var modelData
                        width: 96; height: 86; radius: 20
                        base: Theme.surface
                        onClicked: Desk.add(entry.modelData.type)
                        Column {
                            anchors.centerIn: parent
                            spacing: 6
                            Icon { anchors.horizontalCenter: parent.horizontalCenter; glyph: entry.modelData.glyph; size: 28 }
                            Label { width: 88; horizontalAlignment: Text.AlignHCenter; text: entry.modelData.name; font.pixelSize: 11 }
                        }
                    }
                }
            }
            Field {
                width: parent.width
                hint: "Weather city (empty = guess from your internet address)"
                text: Prefs.get("city", "")
                onAccepted: Desk.setCity(text.trim())
            }
        }
    }
}
