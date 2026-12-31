pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string terminal: "foot"
    readonly property int maxTabs: 10
    readonly property int labelLimit: 7
    readonly property bool iconOnlyInBar: false
}
