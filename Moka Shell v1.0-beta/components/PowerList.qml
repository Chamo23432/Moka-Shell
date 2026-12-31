import QtQuick
import Quickshell
import qs.services

Column {
    id: root
    property bool onLock: false
    property string armed
    spacing: 4

    function run(item) {
        if (item.confirm && armed !== item.name) { armed = item.name; disarm.restart(); return }
        armed = ""
        if (item.name === "Lock") { Lock.lock(); return }
        if (item.name === "Suspend") Lock.lock()
        Quickshell.execDetached(item.cmd)
    }
    Timer { id: disarm; interval: 4000; onTriggered: root.armed = "" }

    Repeater {
        model: [
            { name: "Lock", glyph: "lock", confirm: false, cmd: [] },
            { name: "Suspend", glyph: "bedtime", confirm: false, cmd: ["systemctl", "suspend"] },
            { name: "Restart", glyph: "restart_alt", confirm: true, cmd: ["systemctl", "reboot"] },
            { name: "Shut down", glyph: "power_settings_new", confirm: true, cmd: ["systemctl", "poweroff"] },
            { name: "Log out", glyph: "logout", confirm: true, cmd: ["sh", "-c", 'loginctl terminate-session "$XDG_SESSION_ID"'] }
        ]
        ListRow {
            id: row
            required property var modelData
            width: root.width
            visible: !(root.onLock && (modelData.name === "Lock" || modelData.name === "Log out"))
            glyph: modelData.glyph
            title: modelData.name
            note: root.armed === modelData.name ? "Click again" : ""
            onClicked: root.run(row.modelData)
        }
    }
}
