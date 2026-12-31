import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

Column {
    id: root
    spacing: 10
    property int brightness: 50
    property var monitors: []
    property var previous: null
    property var trial: null

    function change(m, mode, scale) {
        if (previous && previous.name !== m.name) revert()
        if (!previous) previous = {
            name: m.name, mode: `${m.width}x${m.height}@${m.refreshRate.toFixed(2)}`,
            x: m.x, y: m.y, scale: m.scale
        }
        trial = { name: m.name, mode: mode, x: m.x, y: m.y, scale: scale }
        Prefs.applyMonitor(trial)
        countdown.restart()
        reload.restart()
    }
    function revert() {
        if (previous) Prefs.applyMonitor(previous)
        previous = null
        trial = null
        countdown.stop()
        reload.restart()
    }
    Component.onDestruction: if (previous) Prefs.applyMonitor(previous)

    Timer { id: countdown; interval: 12000; onTriggered: root.revert() }
    Timer { id: reload; interval: 600; onTriggered: query.running = true }
    Process {
        id: query
        running: true
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { onStreamFinished: root.monitors = JSON.parse(text) }
    }
    Process {
        running: true
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: root.brightness = parseInt(text.split(",")[3]) || 50 }
    }

    Setting {
        title: "Brightness"
        note: root.brightness + "%"
        Slide {
            from: 5; to: 100; step: 1
            value: root.brightness
            onPicked: v => {
                root.brightness = v
                Quickshell.execDetached(["brightnessctl", "set", v + "%"])
            }
        }
    }
    Setting {
        title: "Night light"
        note: "Warmer colors for the evening"
        Toggle {
            checked: Prefs.get("night", false)
            onToggled: Prefs.set("night", !checked)
        }
    }
    Setting {
        title: "Night light warmth"
        note: Prefs.get("nightTemp", 4500) + " K"
        Slide {
            from: 2500; to: 6000; step: 100
            value: Prefs.get("nightTemp", 4500)
            onPicked: v => {
                Prefs.set("nightTemp", v)
                if (Prefs.get("night", false))
                    Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(v)])
            }
        }
    }

    Setting {
        visible: root.trial !== null
        title: "Keep these display changes?"
        note: "Reverting in 12 seconds"
        Chips {
            options: [{ label: "Keep", value: "keep" }, { label: "Revert", value: "revert" }]
            onPicked: value => {
                if (value === "revert") { root.revert(); return }
                Prefs.saveMonitor(root.trial)
                root.previous = null
                root.trial = null
                countdown.stop()
            }
        }
    }

    Repeater {
        model: root.monitors
        Column {
            id: screenBox
            required property var modelData
            width: root.width
            spacing: 8
            Heading { text: screenBox.modelData.name + " resolution" }
            Chips {
                width: parent.width
                options: [...new Set(screenBox.modelData.availableModes.map(m => m.replace("Hz", "")))]
                    .slice(0, 8).map(m => ({ label: m, value: m }))
                current: `${screenBox.modelData.width}x${screenBox.modelData.height}@${screenBox.modelData.refreshRate.toFixed(2)}`
                onPicked: value => root.change(screenBox.modelData, value, screenBox.modelData.scale)
            }
            Heading { text: "Scale" }
            Chips {
                width: parent.width
                options: [1, 1.25, 1.5, 1.6, 2].map(s => ({ label: Math.round(s * 100) + "%", value: s }))
                current: screenBox.modelData.scale
                onPicked: value => {
                    const m = screenBox.modelData
                    root.change(m, `${m.width}x${m.height}@${m.refreshRate.toFixed(2)}`, value)
                }
            }
        }
    }
}
