import QtQuick
import Quickshell.Services.Pipewire
import qs.components
import qs.services

Column {
    spacing: 8
    readonly property var mic: Pipewire.defaultAudioSource
    PwObjectTracker { objects: mic ? [mic] : [] }

    Setting {
        title: "Lock automatically"
        note: "After no input for"
        Chips {
            options: [0, 1, 5, 10, 30].map(m => ({ label: m ? m + " min" : "Never", value: m }))
            current: Prefs.get("lockMinutes", 0)
            onPicked: value => Prefs.set("lockMinutes", value)
        }
    }
    ListRow {
        width: parent.width
        glyph: "lock"
        title: "Lock now"
        onClicked: {
            Ui.close()
            Prefs.lock()
        }
    }
    Setting {
        title: "Microphone"
        note: "Turn off to mute the default input"
        Toggle {
            checked: !(mic?.audio?.muted ?? true)
            onToggled: if (mic?.audio) mic.audio.muted = checked
        }
    }
    Setting {
        title: "Bluetooth visibility"
        note: "Let nearby devices find this computer"
        Toggle {
            checked: System.bt?.discoverable ?? false
            onToggled: if (System.bt) System.bt.discoverable = !checked
        }
    }
}
