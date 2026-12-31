pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root
    readonly property ListModel items: ListModel {}
    readonly property var catalogue: [
        { type: "stack", name: "Stacked clock", glyph: "schedule", w: 170, h: 200 },
        { type: "cookie", name: "Cookie clock", glyph: "nest_clock_farsight_analog", w: 190, h: 190 },
        { type: "glance", name: "At a glance", glyph: "today", w: 300, h: 90 },
        { type: "weather", name: "Weather", glyph: "partly_cloudy_day", w: 230, h: 110 },
        { type: "battery", name: "Battery ring", glyph: "battery_full", w: 140, h: 140 },
        { type: "media", name: "Now playing", glyph: "music_note", w: 300, h: 120 },
        { type: "calendar", name: "Calendar", glyph: "calendar_month", w: 320, h: 300 },
        { type: "cup", name: "Battery cup", glyph: "coffee", w: 150, h: 170 },
        { type: "brew", name: "Brew timer", glyph: "timer", w: 210, h: 140 },
        { type: "note", name: "Coffee note", glyph: "edit_note", w: 230, h: 180 }
    ]
    property int brewSet: 240
    property int brewLeft: 240
    property bool brewing: false
    property string weather

    function info(type) { return catalogue.find(c => c.type === type) }
    function save() {
        const out = []
        for (let i = 0; i < items.count; i++) {
            const t = items.get(i)
            out.push({ uid: t.uid, type: t.type, px: t.px, py: t.py })
        }
        Prefs.set("widgets", out)
    }
    function indexOf(uid) {
        for (let i = 0; i < items.count; i++)
            if (items.get(i).uid === uid) return i
        return -1
    }
    function add(type) {
        const n = items.count
        items.append({ uid: Date.now(), type: type, px: 0.03 + (n % 4) * 0.04, py: 0.05 + (n % 3) * 0.2 })
        save()
        if (type === "weather") fetch.running = true
    }
    function remove(uid) {
        const i = indexOf(uid)
        if (i >= 0) { items.remove(i); save() }
    }
    function place(uid, px, py) {
        const i = indexOf(uid)
        if (i < 0) return
        items.setProperty(i, "px", px)
        items.setProperty(i, "py", py)
        save()
    }
    function setCity(city) { Prefs.set("city", city); fetch.running = true }
    function setBrew(minutes) { brewing = false; brewSet = minutes * 60; brewLeft = brewSet }

    Component.onCompleted: {
        for (const w of Prefs.get("widgets", [])) items.append(w)
        fetch.running = true
    }

    Timer {
        interval: 1000; repeat: true; running: root.brewing
        onTriggered: {
            root.brewLeft--
            if (root.brewLeft > 0) return
            root.brewing = false
            root.brewLeft = root.brewSet
            Quickshell.execDetached(["notify-send", "-a", "Moka", "Your coffee is ready"])
        }
    }
    Timer {
        interval: 1800000; repeat: true; running: true
        onTriggered: fetch.running = true
    }
    Process {
        id: fetch
        command: ["curl", "-sfm", "10", "-G", "--data-urlencode", "format=%t|%C|%l",
            "https://wttr.in/" + encodeURIComponent(Prefs.get("city", ""))]
        stdout: StdioCollector { onStreamFinished: if (text) root.weather = text.trim() }
    }
}
