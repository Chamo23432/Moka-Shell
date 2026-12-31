import QtQuick
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

Column {
    id: root
    spacing: 10
    property bool choosing: false
    readonly property string paper: Prefs.get("wallpaper", "")

    Heading { text: "Wallpaper" }
    Row {
        spacing: 24
        ClippingRectangle {
            width: 320; height: 162; radius: 14
            color: Theme.cream
            Image {
                anchors.fill: parent
                source: root.paper ? "file://" + encodeURI(root.paper) : Qt.resolvedUrl("../../assets/wallpaper.png")
                sourceSize: Qt.size(640, 324)
                fillMode: Image.PreserveAspectCrop
            }
        }
        Btn {
            width: 180; height: 42; radius: 12
            base: Theme.cream
            onClicked: root.choosing = !root.choosing
            Label { anchors.centerIn: parent; text: root.choosing ? "Done" : "Change Wallpaper..." }
        }
    }
    Loader {
        width: parent.width
        active: root.choosing
        visible: active
        sourceComponent: ImagePicker { onPicked: path => Prefs.set("wallpaper", path) }
    }

    Heading { text: "Theme" }
    Row {
        spacing: 20
        Repeater {
            model: [
                { key: "light", name: "Light", fill: "#F1D9BE", ink: "#543522" },
                { key: "dark", name: "Dark", fill: "#543522", ink: "#F1D9BE" },
                { key: "auto", name: "Auto", fill: "#B68A68", ink: "#F7E5D0" }
            ]
            Btn {
                id: card
                required property var modelData
                width: 130; height: 68; radius: 12
                base: modelData.fill
                hover: modelData.fill
                onClicked: Prefs.set("theme", card.modelData.key)
                Rectangle {
                    x: 100; y: 16; width: 20; height: 20; radius: 10
                    color: "transparent"
                    border.width: 2
                    border.color: card.modelData.ink
                    Rectangle {
                        anchors.centerIn: parent
                        width: 12; height: 12; radius: 6
                        color: card.modelData.ink
                        scale: Theme.mode === card.modelData.key ? 1 : 0
                        Behavior on scale { Spring {} }
                    }
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 46
                    text: card.modelData.name
                    color: card.modelData.ink
                }
            }
        }
    }

    Heading { text: "Accent Color" }
    Row {
        spacing: 16
        Repeater {
            model: ["#543522", "#80563C", "#A57555", "#D2AC88", "#C9A07F", "#DDBB9A"]
            Btn {
                id: dot
                required property string modelData
                readonly property bool chosen: Prefs.get("accent", "#543522") === modelData
                width: 30; height: 30
                base: modelData
                hover: modelData
                border.width: chosen ? 3 : 0
                border.color: Theme.caramel
                onClicked: {
                    Prefs.set("accent", dot.modelData)
                    Prefs.setOpt("general.col.active_border", "rgb(" + dot.modelData.slice(1) + ")")
                }
            }
        }
    }

    Setting {
        title: "Transparency"
        note: "Make windows slightly transparent"
        Toggle {
            checked: Number(Prefs.opt("decoration.active_opacity", 1)) < 1
            onToggled: {
                const on = !checked
                Prefs.setOpt("decoration.active_opacity", on ? 0.92 : 1)
                Prefs.setOpt("decoration.inactive_opacity", on ? 0.86 : 1)
            }
        }
    }
    Setting {
        title: "Window blur"
        Toggle {
            checked: Prefs.flag("decoration.blur.enabled", true)
            onToggled: Prefs.setOpt("decoration.blur.enabled", !checked)
        }
    }
    Setting {
        title: "Window animations"
        Toggle {
            checked: Prefs.flag("animations.enabled", true)
            onToggled: Prefs.setOpt("animations.enabled", !checked)
        }
    }
    Setting {
        title: "Corner rounding"
        Slide {
            to: 24; step: 1
            value: Number(Prefs.opt("decoration.rounding", 10))
            onPicked: v => Prefs.setOpt("decoration.rounding", v)
        }
    }
    Setting {
        title: "Inner gaps"
        Slide {
            to: 20; step: 1
            value: Number(Prefs.opt("general.gaps_in", 5))
            onPicked: v => Prefs.setOpt("general.gaps_in", v)
        }
    }
    Setting {
        title: "Outer gaps"
        Slide {
            to: 40; step: 1
            value: Number(Prefs.opt("general.gaps_out", 10))
            onPicked: v => Prefs.setOpt("general.gaps_out", v)
        }
    }
}
