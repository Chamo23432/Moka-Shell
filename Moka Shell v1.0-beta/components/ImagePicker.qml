import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

Flow {
    id: root
    property var files: []
    signal picked(string path)
    spacing: 8

    Process {
        running: true
        command: ["sh", "-c", 'find "$HOME/Pictures" "$HOME/Downloads" "$1" -maxdepth 3 -type f \\( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \\) 2>/dev/null | head -n 40', "sh", Quickshell.shellPath("assets")]
        stdout: StdioCollector { onStreamFinished: root.files = text.split("\n").filter(f => f) }
    }
    Repeater {
        model: root.files
        Btn {
            id: thumb
            required property string modelData
            width: 120; height: 72; radius: 12
            onClicked: root.picked(thumb.modelData)
            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: 10
                color: "transparent"
                Image {
                    anchors.fill: parent
                    source: "file://" + encodeURI(thumb.modelData)
                    sourceSize: Qt.size(240, 144)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
        }
    }
}
