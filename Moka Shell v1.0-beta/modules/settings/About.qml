import QtQuick
import Quickshell.Io
import qs.components

Column {
    id: root
    spacing: 4
    property var rows: []

    Process {
        running: true
        command: ["sh", "-c", '. /etc/os-release; echo "System|$PRETTY_NAME"; echo "Computer|$(cat /sys/class/dmi/id/product_version 2>/dev/null)"; echo "Kernel|$(uname -r)"; echo "Processor|$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2)"; echo "Memory|$(free -h | awk \'/^Mem/ {print $3 " used of " $2}\')"; echo "Disk|$(df -h / | awk \'NR==2 {print $3 " used of " $2}\')"; echo "Hyprland|$(hyprctl version | head -n1 | cut -d" " -f2)"; echo "Quickshell|$(qs --version | head -n1)"']
        stdout: StdioCollector {
            onStreamFinished: root.rows = text.trim().split("\n").map(l => l.split("|"))
        }
    }

    Item {
        width: parent.width
        height: 190
        Bean {
            id: logo
            anchors.horizontalCenter: parent.horizontalCenter
            y: 10
            size: 130
            Component.onCompleted: arrive.start()
            ParallelAnimation {
                id: arrive
                NumberAnimation { target: logo; property: "rotation"; from: -320; to: 40; duration: 1100; easing.type: Easing.OutBack }
                NumberAnimation { target: logo; property: "scale"; from: 0; to: 1; duration: 900; easing.type: Easing.OutElastic }
            }
            MouseArea { anchors.fill: parent; onClicked: arrive.restart() }
        }
        Label {
            id: title
            anchors.horizontalCenter: parent.horizontalCenter
            y: 148
            text: "Moka Shell"
            font.pixelSize: 28
            font.weight: Font.Bold
            Enter { target: title; delay: 400; running: true }
        }
    }

    Repeater {
        model: root.rows
        Setting {
            id: row
            required property var modelData
            title: modelData[0]
            Label { width: 300; horizontalAlignment: Text.AlignRight; text: row.modelData[1] ?? "" }
        }
    }
}
