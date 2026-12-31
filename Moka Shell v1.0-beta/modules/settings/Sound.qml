import QtQuick
import Quickshell.Services.Pipewire
import qs.components

Column {
    id: root
    spacing: 8
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)
    PwObjectTracker { objects: root.nodes }

    Repeater {
        model: [{ title: "Output", out: true }, { title: "Input", out: false }]
        Column {
            id: section
            required property var modelData
            readonly property var active: modelData.out ? Pipewire.defaultAudioSink : Pipewire.defaultAudioSource
            width: root.width
            spacing: 6
            Heading { text: section.modelData.title }
            Setting {
                title: "Volume"
                note: Math.round((section.active?.audio?.volume ?? 0) * 100) + "%"
                Slide {
                    value: section.active?.audio?.volume ?? 0
                    onMoved: v => { if (section.active?.audio) section.active.audio.volume = v }
                }
            }
            Setting {
                title: "Mute"
                Toggle {
                    checked: section.active?.audio?.muted ?? false
                    onToggled: if (section.active?.audio) section.active.audio.muted = !checked
                }
            }
            Repeater {
                model: root.nodes.filter(n => n.isSink === section.modelData.out)
                ListRow {
                    id: device
                    required property var modelData
                    width: section.width
                    glyph: section.modelData.out ? "speaker" : "mic"
                    title: modelData.description || modelData.name
                    note: modelData === section.active ? "In use" : ""
                    onClicked: {
                        if (section.modelData.out) Pipewire.preferredDefaultAudioSink = device.modelData
                        else Pipewire.preferredDefaultAudioSource = device.modelData
                    }
                }
            }
        }
    }
}
