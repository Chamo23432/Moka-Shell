import QtQuick
import qs.components
import qs.services

Column {
    spacing: 8

    Heading { text: "Pointer" }
    Setting {
        title: "Speed"
        Slide {
            from: -1; to: 1; step: 0.05
            value: Number(Prefs.opt("input.sensitivity", 0))
            onPicked: v => Prefs.setOpt("input.sensitivity", v)
        }
    }
    Setting {
        title: "Acceleration"
        Chips {
            options: [{ label: "Flat", value: "flat" }, { label: "Adaptive", value: "adaptive" }]
            current: Prefs.opt("input.accel_profile", "adaptive")
            onPicked: value => Prefs.setOpt("input.accel_profile", value)
        }
    }
    Setting {
        title: "Left-handed buttons"
        Toggle {
            checked: Prefs.flag("input.left_handed", false)
            onToggled: Prefs.setOpt("input.left_handed", !checked)
        }
    }
    Setting {
        title: "Natural scrolling (mouse)"
        Toggle {
            checked: Prefs.flag("input.natural_scroll", false)
            onToggled: Prefs.setOpt("input.natural_scroll", !checked)
        }
    }
    Setting {
        title: "Scroll speed"
        Slide {
            from: 0.2; to: 2; step: 0.1
            value: Number(Prefs.opt("input.scroll_factor", 1))
            onPicked: v => Prefs.setOpt("input.scroll_factor", v)
        }
    }

    Heading { text: "Touchpad" }
    Setting {
        title: "Natural scrolling"
        Toggle {
            checked: Prefs.flag("input.touchpad.natural_scroll", false)
            onToggled: Prefs.setOpt("input.touchpad.natural_scroll", !checked)
        }
    }
    Setting {
        title: "Tap to click"
        Toggle {
            checked: Prefs.flag("input.touchpad.tap_to_click", true)
            onToggled: Prefs.setOpt("input.touchpad.tap_to_click", !checked)
        }
    }
    Setting {
        title: "Disable while typing"
        Toggle {
            checked: Prefs.flag("input.touchpad.disable_while_typing", true)
            onToggled: Prefs.setOpt("input.touchpad.disable_while_typing", !checked)
        }
    }
}
