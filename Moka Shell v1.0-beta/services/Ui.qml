pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property string mode: ""
    property string screenName: ""
    property int editId: -1
    property int page: 0
    property real menuX: 0
    property real menuY: 0

    function open(m, s) { screenName = s; mode = m }
    function close() { mode = "" }
    function toggle(m, s) {
        if (mode === m && screenName === s) close()
        else open(m, s)
    }
}
