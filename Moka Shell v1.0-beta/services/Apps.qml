pragma Singleton
import QtQuick
import Quickshell
import qs.config
import qs.services

Singleton {
    readonly property var all: [...DesktopEntries.applications.values]
        .sort((a, b) => a.name.localeCompare(b.name))

    function resolve(key) {
        return DesktopEntries.byId(key) || DesktopEntries.heuristicLookup(key)
    }
    function list(keys) {
        const loaded = all.length
        const out = []
        for (const k of keys) {
            const e = resolve(k)
            if (e && !out.includes(e)) out.push(e)
        }
        return out
    }
    function search(query) {
        const q = query.trim().toLowerCase()
        if (!q) return all
        const score = e => {
            const n = e.name.toLowerCase()
            if (n.startsWith(q)) return 3
            if (n.includes(q)) return 2
            const extra = [e.genericName, e.comment, ...e.keywords].join(" ").toLowerCase()
            return extra.includes(q) ? 1 : 0
        }
        return all.filter(e => score(e) > 0).sort((a, b) => score(b) - score(a))
    }
    function launch(e) {
        if (!e) return
        Hypr.expect()
        if (e.runInTerminal)
            Quickshell.execDetached({
                command: [Config.terminal, "-e", ...e.command],
                workingDirectory: e.workingDirectory || Quickshell.env("HOME")
            })
        else e.execute()
        Ui.close()
    }
}
