import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root
    spacing: 8
    property string edge: "top"
    property string adding: "actions"
    property string glyph: "terminal"
    readonly property var list: Touch.config(edge)

    function add(item) { Touch.setConfig(edge, [...list, item]) }
    function remove(i) { Touch.setConfig(edge, list.filter((x, n) => n !== i)) }
    function move(i, step) {
        const j = i + step
        if (j < 0 || j >= list.length) return
        const next = [...list]
        next[i] = list[j]
        next[j] = list[i]
        Touch.setConfig(edge, next)
    }
    function title(c) {
        if (c.kind === "app") return Apps.resolve(c.app)?.name ?? c.app
        if (c.kind === "custom") return c.label
        return Touch.action(c.kind)?.label ?? c.kind
    }
    function icon(c) {
        if (c.kind === "app") return "widgets"
        return c.kind === "custom" ? c.glyph : Touch.action(c.kind)?.glyph ?? "help"
    }

    component Small: Btn {
        property string glyph
        width: 30; height: 30
        base: Theme.cream
        Icon { anchors.centerIn: parent; glyph: parent.glyph; size: 16 }
    }

    Setting {
        title: "Edge gestures"
        note: Touch.status
        Toggle {
            checked: Prefs.get("gestures", true)
            onToggled: Prefs.set("gestures", !checked)
        }
    }

    Heading { text: "What each edge does" }
    Chips {
        width: parent.width
        options: [{ label: "Top", value: "top" }, { label: "Left", value: "left" }, { label: "Right", value: "right" }]
        current: root.edge
        onPicked: value => root.edge = value
    }
    Setting {
        title: "Use this edge"
        Toggle {
            checked: Prefs.get("on." + root.edge, true)
            onToggled: Prefs.set("on." + root.edge, !checked)
        }
    }

    Repeater {
        model: root.list
        Setting {
            id: row
            required property var modelData
            required property int index
            title: root.title(modelData)
            Icon { glyph: root.icon(row.modelData); anchors.verticalCenter: parent.verticalCenter }
            Small { glyph: "arrow_upward"; onClicked: root.move(row.index, -1) }
            Small { glyph: "arrow_downward"; onClicked: root.move(row.index, 1) }
            Small { glyph: "delete"; onClicked: root.remove(row.index) }
        }
    }
    ListRow {
        width: parent.width
        glyph: "restart_alt"
        title: "Reset this edge"
        onClicked: Touch.setConfig(root.edge, null)
    }

    Heading { text: "Add to this edge (12 icons at most)" }
    Chips {
        width: parent.width
        options: [{ label: "Actions", value: "actions" }, { label: "Apps", value: "apps" }, { label: "Command", value: "command" }]
        current: root.adding
        onPicked: value => root.adding = value
    }

    Flow {
        visible: root.adding === "actions"
        width: parent.width
        spacing: 8
        Repeater {
            model: Touch.actions
            Btn {
                id: act
                required property var modelData
                width: inner.width + 24
                height: 34
                base: Theme.cream
                onClicked: root.add({ kind: act.modelData.kind })
                Row {
                    id: inner
                    anchors.centerIn: parent
                    spacing: 6
                    Icon { glyph: act.modelData.glyph; size: 16 }
                    Label { text: act.modelData.label }
                }
            }
        }
    }

    Column {
        visible: root.adding === "apps"
        width: parent.width
        spacing: 4
        Field { id: find; width: parent.width; hint: "Search apps..." }
        Repeater {
            model: Apps.search(find.text).slice(0, 8)
            ListRow {
                id: found
                required property var modelData
                width: find.width
                glyph: "add"
                title: modelData.name
                onClicked: root.add({ kind: "app", app: found.modelData.id })
            }
        }
    }

    Column {
        visible: root.adding === "command"
        width: parent.width
        spacing: 8
        Field { id: cmdName; width: parent.width; hint: "Name" }
        Field { id: cmdText; width: parent.width; hint: "Command, for example: firefox --private-window" }
        Flow {
            width: parent.width
            spacing: 6
            Repeater {
                model: ["terminal", "public", "folder", "music_note", "movie", "code", "photo_camera", "coffee", "rocket_launch", "bolt"]
                Btn {
                    id: pick
                    required property string modelData
                    width: 36; height: 36; radius: 10
                    base: root.glyph === modelData ? Theme.latte : Theme.cream
                    onClicked: root.glyph = pick.modelData
                    Icon { anchors.centerIn: parent; glyph: pick.modelData; size: 18 }
                }
            }
        }
        ListRow {
            width: parent.width
            glyph: "add"
            title: "Add command"
            onClicked: {
                if (!cmdName.text.trim() || !cmdText.text.trim()) return
                root.add({ kind: "custom", label: cmdName.text.trim(), cmd: cmdText.text, glyph: root.glyph })
                cmdName.text = ""
                cmdText.text = ""
            }
        }
    }

    Heading { text: "Look and feel" }
    Setting {
        title: "Animation"
        Chips {
            options: [{ label: "Bouncy", value: "bouncy" }, { label: "Smooth", value: "smooth" }, { label: "Snappy", value: "snappy" }]
            current: Prefs.get("gestureStyle", "bouncy")
            onPicked: value => Prefs.set("gestureStyle", value)
        }
    }
    Setting {
        title: "Icon size"
        Slide {
            from: 36; to: 60; step: 2
            value: Prefs.get("gestureSize", 46)
            onPicked: v => Prefs.set("gestureSize", v)
        }
    }
    Setting {
        title: "Magnification"
        Slide {
            from: 0.1; to: 1.1; step: 0.1
            value: Prefs.get("gestureZoom", 0.7)
            onPicked: v => Prefs.set("gestureZoom", v)
        }
    }
    Setting {
        title: "Magnified neighbours"
        Slide {
            from: 1; to: 3.5; step: 0.5
            value: Prefs.get("gestureSpread", 2)
            onPicked: v => Prefs.set("gestureSpread", v)
        }
    }
    Setting {
        title: "Show names"
        Toggle {
            checked: Prefs.get("gestureLabels", true)
            onToggled: Prefs.set("gestureLabels", !checked)
        }
    }

    Heading { text: "Finger" }
    Setting {
        title: "Edge width"
        note: "Narrower avoids accidents"
        Slide {
            from: 0.04; to: 0.15; step: 0.01
            value: Prefs.get("edgeSize", 0.08)
            onPicked: v => Prefs.set("edgeSize", v)
        }
    }
    Setting {
        title: "Slide distance to open"
        Slide {
            from: 0.03; to: 0.15; step: 0.01
            value: Prefs.get("edgeTravel", 0.06)
            onPicked: v => Prefs.set("edgeTravel", v)
        }
    }
    Setting {
        title: "Selection travel"
        note: "Further right means less finger movement"
        Slide {
            from: 0.05; to: 0.3; step: 0.01
            value: Prefs.get("gestureMargin", 0.15)
            onPicked: v => Prefs.set("gestureMargin", v)
        }
    }
}
