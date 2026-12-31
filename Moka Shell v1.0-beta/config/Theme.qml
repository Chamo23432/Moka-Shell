pragma Singleton
import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root
    SystemClock { id: clock; precision: SystemClock.Hours }
    readonly property string mode: Prefs.get("theme", "light")
    readonly property bool dark: mode === "dark"
        || (mode === "auto" && (clock.hours >= 19 || clock.hours < 7))
    readonly property color picked: Prefs.get("accent", "#543522")
    readonly property color accent: dark ? Qt.lighter(picked, 1.7) : picked
    readonly property color onAccent:
        accent.r * 0.3 + accent.g * 0.6 + accent.b * 0.1 > 0.55 ? "#2E1D14" : "#F7E5D0"

    property color cream: dark ? "#2E1D14" : "#F1D9BE"
    property color surface: dark ? "#3D281B" : "#F7E5D0"
    property color espresso: dark ? "#F1D9BE" : "#543522"
    property color mocha: dark ? "#D8B596" : "#80563C"
    readonly property color caramel: "#B68A68"
    readonly property color latte: Qt.tint(surface, Qt.rgba(accent.r, accent.g, accent.b, 0.3))
    readonly property color clear: Qt.rgba(cream.r, cream.g, cream.b, 0)
    Behavior on cream { ColorAnimation { duration: 350 } }
    Behavior on surface { ColorAnimation { duration: 350 } }
    Behavior on espresso { ColorAnimation { duration: 350 } }
    Behavior on mocha { ColorAnimation { duration: 350 } }

    onDarkChanged: if (Prefs.data.theme)
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface",
            "color-scheme", dark ? "prefer-dark" : "prefer-light"])

    readonly property string font: "Inter"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int barH: 42
    readonly property int fast: 160
    readonly property int slow: 480
    readonly property var curve: [0.05, 0.7, 0.1, 1, 1, 1]
}
