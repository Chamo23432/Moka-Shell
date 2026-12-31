import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root
    spacing: 10
    readonly property var layouts: String(Prefs.opt("input.kb_layout", "us")).split(",")

    Heading { text: "Layouts (click to add or remove, Alt+Shift switches)" }
    Flow {
        width: parent.width
        spacing: 8
        Repeater {
            model: [["us", "English US"], ["gb", "English UK"], ["ara", "Arabic"],
                    ["fr", "French"], ["de", "German"], ["es", "Spanish"]]
            Btn {
                id: lay
                required property var modelData
                readonly property bool chosen: root.layouts.includes(modelData[0])
                width: caption.width + 28
                height: 34
                base: chosen ? Theme.accent : Theme.cream
                hover: chosen ? Theme.accent : Theme.latte
                onClicked: {
                    const code = lay.modelData[0]
                    const next = lay.chosen ? root.layouts.filter(l => l !== code) : [...root.layouts, code]
                    if (!next.length) return
                    Prefs.setOpt("input.kb_layout", next.join(","))
                    if (next.length > 1) Prefs.setOpt("input.kb_options", "grp:alt_shift_toggle")
                }
                Label {
                    id: caption
                    anchors.centerIn: parent
                    text: lay.modelData[1]
                    color: lay.chosen ? Theme.onAccent : Theme.espresso
                }
            }
        }
    }
    Setting {
        title: "Repeat speed"
        note: Prefs.opt("input.repeat_rate", 25) + " per second"
        Slide {
            from: 10; to: 60; step: 1
            value: Number(Prefs.opt("input.repeat_rate", 25))
            onPicked: v => Prefs.setOpt("input.repeat_rate", v)
        }
    }
    Setting {
        title: "Delay before repeat"
        note: Prefs.opt("input.repeat_delay", 600) + " ms"
        Slide {
            from: 200; to: 1000; step: 50
            value: Number(Prefs.opt("input.repeat_delay", 600))
            onPicked: v => Prefs.setOpt("input.repeat_delay", v)
        }
    }
    Setting {
        title: "Num Lock on at login"
        Toggle {
            checked: Prefs.flag("input.numlock_by_default", false)
            onToggled: Prefs.setOpt("input.numlock_by_default", !checked)
        }
    }
    Field { width: parent.width; hint: "Type here to test" }
}
