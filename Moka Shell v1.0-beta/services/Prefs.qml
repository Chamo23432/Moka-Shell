pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

Singleton {
    id: root
    property var data: ({})
    property var hyprNow: ({})
    readonly property var keys: [
        "decoration.active_opacity", "decoration.rounding", "decoration.blur.enabled",
        "general.gaps_in", "general.gaps_out", "animations.enabled",
        "input.kb_layout", "input.repeat_rate", "input.repeat_delay", "input.numlock_by_default",
        "input.sensitivity", "input.accel_profile", "input.left_handed", "input.natural_scroll",
        "input.scroll_factor", "input.touchpad.natural_scroll", "input.touchpad.tap_to_click",
        "input.touchpad.disable_while_typing"
    ]

    FileView {
        id: file
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        printErrors: false
    }

    function get(key, fallback) { return data[key] ?? fallback }
    function set(key, value) {
        const d = Object.assign({}, data)
        d[key] = value
        data = d
        file.setText(JSON.stringify(d, null, 2))
    }
    function opt(key, fallback) { return data["hypr." + key] ?? hyprNow[key] ?? fallback }
    function flag(key, fallback) {
        const v = opt(key, fallback)
        return v === true || v === 1 || v === "true"
    }
    function setOpt(key, value) {
        set("hypr." + key, value)
        apply(key, value)
    }
    function apply(key, value) {
        const v = typeof value === "string" ? JSON.stringify(value) : String(value)
        Quickshell.execDetached(Hyprland.usingLua
            ? ["hyprctl", "eval", `hl.config({ ["${key}"] = ${v} })`]
            : ["hyprctl", "keyword", key.replace(/\./g, ":"), String(value)])
    }
    function applyMonitor(m) {
        Quickshell.execDetached(Hyprland.usingLua
            ? ["hyprctl", "eval", `hl.monitor({ output = "${m.name}", mode = "${m.mode}", position = "${m.x}x${m.y}", scale = ${m.scale} })`]
            : ["hyprctl", "keyword", "monitor", `${m.name},${m.mode},${m.x}x${m.y},${m.scale}`])
    }
    function saveMonitor(m) {
        const all = Object.assign({}, get("monitors", {}))
        all[m.name] = m
        set("monitors", all)
    }
    function applyAll() {
        for (const k in data)
            if (k.startsWith("hypr.")) apply(k.slice(5), data[k])
        for (const m of Object.values(get("monitors", {}))) applyMonitor(m)
    }
    function lock() { Lock.lock() }
    Component.onCompleted: {
        try { data = JSON.parse(file.text()) } catch (e) {}
        startup.start()
    }
    Timer { id: startup; interval: 900; onTriggered: root.applyAll() }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") startup.restart()
        }
    }

    Process {
        running: true
        command: ["sh", "-c", 'for k in "$@"; do c=$(echo "$k" | tr . :); o=$(hyprctl -j getoption "$c"); case $o in "{"*) ;; *) o=$(hyprctl -j getoption "$k");; esac; printf "%s|" "$k"; echo "$o" | tr -d "\\n"; echo; done', "sh", ...root.keys]
        stdout: StdioCollector {
            onStreamFinished: {
                const now = {}
                for (const line of text.split("\n")) {
                    const cut = line.indexOf("|")
                    if (cut < 0) continue
                    const key = line.slice(0, cut)
                    try {
                        const o = JSON.parse(line.slice(cut + 1))
                        let v = o.bool ?? o.int ?? o.float ?? o.str ?? o.custom ?? o.css
                        if (key.includes("gaps")) v = parseFloat(v)
                        now[key] = v
                    } catch (e) {}
                }
                root.hyprNow = now
            }
        }
    }

    Process {
        command: ["hyprsunset", "-t", String(root.get("nightTemp", 4500))]
        running: root.get("night", false)
    }

    IdleMonitor {
        enabled: root.get("lockMinutes", 0) > 0
        timeout: Math.max(1, root.get("lockMinutes", 0)) * 60
        onIsIdleChanged: if (isIdle) root.lock()
    }
}
