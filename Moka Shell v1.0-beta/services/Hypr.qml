pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    property var open: ({})
    property int pending: -1

    function focusedScreen() {
        return Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name
    }
    function go(id) {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = "${id}" })`
            : `workspace ${id}`)
    }
    function windows(id) {
        return Object.values(open).filter(w => w === id).length
    }
    function isEmpty(id) {
        return pending !== id && windows(id) === 0
    }
    function expect() {
        pending = Hyprland.focusedWorkspace?.id ?? -1
        giveUp.restart()
    }
    function put(address, id) {
        const m = Object.assign({}, open)
        if (id === null) delete m[address]
        else m[address] = id
        open = m
    }

    Timer { id: giveUp; interval: 6000; onTriggered: root.pending = -1 }

    Process {
        command: ["hyprctl", "clients", "-j"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const m = {}
                for (const c of JSON.parse(text))
                    m[c.address.replace("0x", "")] = c.workspace.id
                root.open = Object.assign(m, root.open)
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const p = event.data.split(",")
            if (event.name === "openwindow") {
                const ws = Hyprland.workspaces.values.find(w => w.name === p[1])
                root.put(p[0], ws ? ws.id : Number(p[1]))
                root.pending = -1
            } else if (event.name === "closewindow") {
                root.put(p[0], null)
            } else if (event.name === "movewindowv2") {
                root.put(p[0], Number(p[1]))
            } else if (event.name === "fullscreen") {
                Hyprland.refreshWorkspaces()
            }
        }
    }
}
