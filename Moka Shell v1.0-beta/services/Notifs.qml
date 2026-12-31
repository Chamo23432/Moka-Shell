pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.services

Singleton {
    id: root
    readonly property bool dnd: Prefs.get("dnd", false)
    readonly property var list: [...server.trackedNotifications.values].reverse()
    property var latest: null
    readonly property var toast: latest && list.includes(latest) ? latest : null

    function clear() { for (const n of [...list]) n.dismiss() }

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true
            if (!root.dnd && !Lock.locked) { root.latest = n; hide.restart() }
        }
    }
    Timer { id: hide; interval: 5000; onTriggered: root.latest = null }
}
