import QtQuick
import Quickshell
import qs.config

Item {
    id: root
    property var entry
    property real size: 32
    readonly property string source: !entry?.icon ? ""
        : entry.icon.startsWith("/") ? "file://" + entry.icon
        : Quickshell.iconPath(entry.icon, true)
    width: size
    height: size

    Image {
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        asynchronous: true
    }
    Label {
        anchors.centerIn: parent
        visible: root.source === ""
        text: root.entry?.name.charAt(0) ?? ""
        font.pixelSize: root.size * 0.7
        font.weight: Font.Bold
    }
}
