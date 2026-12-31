import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.config

Column {
    id: root
    spacing: 8
    readonly property string home: Quickshell.env("HOME")
    property string fullName
    property string armed
    property bool choosing: false
    property int version: 0

    function run(key, command) {
        if (armed !== key) { armed = key; disarm.restart(); return }
        Quickshell.execDetached(command)
    }
    Timer { id: disarm; interval: 4000; onTriggered: root.armed = "" }
    Process {
        running: true
        command: ["sh", "-c", 'getent passwd "$USER" | cut -d: -f5 | cut -d, -f1']
        stdout: StdioCollector { onStreamFinished: root.fullName = text.trim() }
    }
    Process {
        id: copy
        onExited: root.version++
    }

    Row {
        spacing: 16
        ClippingRectangle {
            width: 72; height: 72; radius: 36
            color: Theme.latte
            Icon { anchors.centerIn: parent; glyph: "person"; size: 36 }
            Image {
                anchors.fill: parent
                source: root.version >= 0 ? "file://" + root.home + "/.face" : ""
                cache: false
                fillMode: Image.PreserveAspectCrop
                id: face
                Connections {
                    target: root
                    function onVersionChanged() {
                        face.source = ""
                        face.source = "file://" + root.home + "/.face"
                    }
                }
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { text: root.fullName || Quickshell.env("USER"); font.pixelSize: 18; font.weight: Font.Bold }
            Label { text: Quickshell.env("USER"); color: Theme.mocha }
        }
    }

    ListRow {
        width: parent.width
        glyph: "image"
        title: root.choosing ? "Close pictures" : "Change picture"
        onClicked: root.choosing = !root.choosing
    }
    Loader {
        width: parent.width
        active: root.choosing
        visible: active
        sourceComponent: ImagePicker {
            onPicked: path => {
                copy.command = ["cp", path, root.home + "/.face"]
                copy.running = true
                root.choosing = false
            }
        }
    }
    ListRow {
        width: parent.width
        glyph: "password"
        title: "Change password"
        onClicked: Quickshell.execDetached([Config.terminal, "-e", "passwd"])
    }
    ListRow {
        width: parent.width
        glyph: "badge"
        title: "Change full name"
        onClicked: Quickshell.execDetached([Config.terminal, "-e", "chfn"])
    }

    Heading { text: "Session" }
    Repeater {
        model: [
            { name: "Suspend", glyph: "bedtime", cmd: ["systemctl", "suspend"] },
            { name: "Restart", glyph: "restart_alt", cmd: ["systemctl", "reboot"] },
            { name: "Shut down", glyph: "power_settings_new", cmd: ["systemctl", "poweroff"] },
            { name: "Log out", glyph: "logout", cmd: ["sh", "-c", 'loginctl terminate-session "$XDG_SESSION_ID"'] }
        ]
        ListRow {
            id: power
            required property var modelData
            width: root.width
            glyph: modelData.glyph
            title: modelData.name
            note: root.armed === modelData.name ? "Click again" : ""
            onClicked: root.run(power.modelData.name, power.modelData.cmd)
        }
    }
}
