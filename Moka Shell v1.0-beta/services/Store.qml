pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

Singleton {
    id: root
    readonly property ListModel tabs: ListModel {}
    readonly property int count: tabs.count
    property var pins: ({})
    property var barPins: []
    property int closingId: -1
    property int revision: 0

    FileView {
        id: file
        path: Quickshell.statePath("moka.json")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        let d = null
        try { d = JSON.parse(file.text()) } catch (e) {}
        if (!d || !d.tabs || !d.tabs.length) {
            const home = ["firefox", "org.gnome.Nautilus", "code", "spotify", "discord"]
            d = {
                tabs: [
                    { wsId: 1, name: "Home", glyph: "home" },
                    { wsId: 2, name: "Development", glyph: "code" },
                    { wsId: 3, name: "Gaming", glyph: "sports_esports" },
                    { wsId: 4, name: "School", glyph: "school" }
                ],
                pins: { "1": home, "2": ["code", "firefox"], "3": ["steam", "discord"], "4": ["firefox"] },
                barPins: []
            }
        }
        for (const t of d.tabs.slice(0, Config.maxTabs))
            tabs.append({ wsId: t.wsId, name: t.name, glyph: t.glyph })
        pins = d.pins || {}
        barPins = d.barPins || []
    }

    function save() {
        const list = []
        for (let i = 0; i < tabs.count; i++) {
            const t = tabs.get(i)
            list.push({ wsId: t.wsId, name: t.name, glyph: t.glyph })
        }
        revision++
        file.setText(JSON.stringify({ tabs: list, pins: pins, barPins: barPins }, null, 2))
    }
    function indexOf(id) {
        for (let i = 0; i < tabs.count; i++)
            if (tabs.get(i).wsId === id) return i
        return -1
    }
    function create(name, glyph) {
        if (tabs.count >= Config.maxTabs) return -1
        let id = 1
        while (indexOf(id) >= 0) id++
        tabs.append({ wsId: id, name: name, glyph: glyph })
        save()
        return id
    }
    function update(id, name, glyph) {
        const i = indexOf(id)
        if (i < 0) return
        tabs.setProperty(i, "name", name)
        tabs.setProperty(i, "glyph", glyph)
        save()
    }
    function remove(id) {
        if (tabs.count <= 1 || closingId >= 0) return
        closingId = id
        remover.start()
    }
    function toggled(keys, entry) {
        const out = keys.filter(k => Apps.resolve(k)?.id !== entry.id)
        if (out.length === keys.length) out.push(entry.id)
        return out
    }
    function togglePin(ws, entry) {
        const p = Object.assign({}, pins)
        p[ws] = toggled(p[ws] || [], entry)
        pins = p
        save()
    }
    function toggleBar(entry) {
        barPins = toggled(barPins, entry).slice(0, 6)
        save()
    }
    function has(keys, entry) {
        return (keys || []).some(k => Apps.resolve(k)?.id === entry.id)
    }

    Timer {
        id: remover
        interval: Theme.slow
        onTriggered: {
            const i = root.indexOf(root.closingId)
            if (i >= 0) root.tabs.remove(i)
            const p = Object.assign({}, root.pins)
            delete p[root.closingId]
            root.pins = p
            root.closingId = -1
            root.save()
        }
    }
}
