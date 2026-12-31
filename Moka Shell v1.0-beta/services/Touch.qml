pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.services

Singleton {
    id: root
    property bool shown: false
    property bool firing: false
    property string zone: "top"
    property real along: 0.5
    property var items: []
    property string screenName
    property string status: "Starting..."
    property bool retry: false

    readonly property var actions: [
        { kind: "pinned", label: "Pinned apps", glyph: "keep" },
        { kind: "tabs", label: "All tabs", glyph: "tab" },
        { kind: "apps", label: "All apps", glyph: "apps" },
        { kind: "search", label: "Search", glyph: "search" },
        { kind: "prev", label: "Previous", glyph: "skip_previous" },
        { kind: "play", label: "Play / Pause", glyph: "play_pause" },
        { kind: "next", label: "Next", glyph: "skip_next" },
        { kind: "down", label: "Volume down", glyph: "volume_down" },
        { kind: "up", label: "Volume up", glyph: "volume_up" },
        { kind: "mute", label: "Mute", glyph: "volume_off" },
        { kind: "mic", label: "Mute mic", glyph: "mic_off" },
        { kind: "dim", label: "Dimmer", glyph: "brightness_low" },
        { kind: "bright", label: "Brighter", glyph: "brightness_high" },
        { kind: "night", label: "Night light", glyph: "bedtime" },
        { kind: "close", label: "Close window", glyph: "close" },
        { kind: "full", label: "Fullscreen", glyph: "fullscreen" },
        { kind: "float", label: "Float window", glyph: "picture_in_picture" },
        { kind: "settings", label: "Settings", glyph: "settings" },
        { kind: "lock", label: "Lock", glyph: "lock" }
    ]

    readonly property bool wanted: Prefs.get("gestures", true)
    readonly property string args: {
        const edges = ["top", "left", "right"].filter(e => Prefs.get("on." + e, true)).join(",")
        return Prefs.get("edgeSize", 0.08) + " " + Prefs.get("edgeTravel", 0.06) + " " + (edges || "none")
    }
    readonly property real margin: Prefs.get("gestureMargin", 0.15)
    readonly property real cursor: items.length < 2 ? 0
        : Math.max(0, Math.min(1, (along - margin) / (1 - 2 * margin))) * (items.length - 1)
    readonly property int selected: Math.round(cursor)
    readonly property var current: items[selected] ?? null
    readonly property var player:
        Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property var mic: Pipewire.defaultAudioSource
    PwObjectTracker { objects: root.mic ? [root.mic] : [] }

    onArgsChanged: restart()
    function restart() { retry = true; again.restart() }

    function action(kind) { return actions.find(a => a.kind === kind) }
    function defaults(edge) {
        const kinds = edge === "top" ? ["pinned", "apps"]
            : edge === "left" ? ["tabs"]
            : ["prev", "play", "next", "down", "up", "mute", "night", "settings", "lock"]
        return kinds.map(k => ({ kind: k }))
    }
    function config(edge) { return Prefs.get("edge." + edge, defaults(edge)) }
    function setConfig(edge, list) { Prefs.set("edge." + edge, list) }

    function appItem(e) { return { kind: "app", label: e.name, entry: e } }
    function build(z) {
        const out = []
        for (const c of config(z)) {
            if (c.kind === "pinned") {
                const ws = Hyprland.focusedWorkspace?.id ?? 1
                for (const e of Apps.list([...Store.barPins, ...(Store.pins[ws] || [])]))
                    out.push(appItem(e))
            } else if (c.kind === "tabs") {
                for (let i = 0; i < Store.count; i++) {
                    const t = Store.tabs.get(i)
                    out.push({ kind: "ws", label: t.name, glyph: t.glyph, id: t.wsId })
                }
            } else if (c.kind === "app") {
                const e = Apps.resolve(c.app)
                if (e) out.push(appItem(e))
            } else if (c.kind === "custom") out.push(c)
            else if (action(c.kind)) out.push(action(c.kind))
        }
        return out.slice(0, 12)
    }

    function dispatch(code) { Hyprland.dispatch(code) }
    function run(item) {
        switch (item.kind) {
        case "app": Apps.launch(item.entry); break
        case "apps": Ui.open("apps", screenName); break
        case "search": Ui.open("search", screenName); break
        case "settings": Ui.open("settings", screenName); break
        case "ws": Ui.close(); Hypr.go(item.id); break
        case "prev": if (player?.canGoPrevious) player.previous(); break
        case "play": if (player?.canTogglePlaying) player.togglePlaying(); break
        case "next": if (player?.canGoNext) player.next(); break
        case "down": System.setVolume(System.volume - 0.1); break
        case "up": System.setVolume(System.volume + 0.1); break
        case "mute": if (System.sink?.audio) System.sink.audio.muted = !System.muted; break
        case "mic": if (mic?.audio) mic.audio.muted = !mic.audio.muted; break
        case "dim": Quickshell.execDetached(["brightnessctl", "set", "10%-"]); break
        case "bright": Quickshell.execDetached(["brightnessctl", "set", "10%+"]); break
        case "night": Prefs.set("night", !Prefs.get("night", false)); break
        case "close": dispatch("hl.dsp.window.close()"); break
        case "full": dispatch("hl.dsp.window.fullscreen()"); break
        case "float": dispatch('hl.dsp.window.float({ action = "toggle" })'); break
        case "lock": Prefs.lock(); break
        case "custom": Quickshell.execDetached(["sh", "-c", item.cmd]); break
        }
    }

    function handle(m) {
        if (Lock.locked && m.t !== "ready" && m.t !== "error") return
        if (m.t === "swipe") { Ui.open(m.what, Hypr.focusedScreen()); return }
        if (m.t === "double2") {
            const ws = Hyprland.focusedWorkspace?.id ?? 1
            if (Hypr.isEmpty(ws) && (Ui.mode === "" || Ui.mode === "menu")) Lock.lock()
            return
        }
        if (m.t === "ready") status = "Using " + m.name
        else if (m.t === "error") status = m.text
        else if (m.t === "begin") {
            fire.stop()
            firing = false
            shown = false
            zone = m.zone
            screenName = Hypr.focusedScreen()
            along = m.along
            items = build(m.zone)
            shown = items.length > 0
        } else if (m.t === "move") along = m.along
        else if (m.t === "cancel") shown = false
        else if (m.t === "end" && shown && current) {
            firing = true
            fire.restart()
            run(current)
        }
    }

    Timer { id: again; interval: 1500; onTriggered: root.retry = false }
    Timer { id: fire; interval: 340; onTriggered: { root.shown = false; root.firing = false } }

    Process {
        command: ["/usr/bin/python", "-u", Quickshell.shellPath("services/trackpad.py"), ...root.args.split(" ")]
        running: root.wanted && !root.retry
        stdout: SplitParser { onRead: line => root.handle(JSON.parse(line)) }
        stderr: SplitParser { onRead: line => console.warn(line) }
        onExited: {
            root.shown = false
            if (root.wanted) root.restart()
        }
    }
}
