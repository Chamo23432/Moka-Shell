import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.config
import qs.modules

Column {
    id: root
    spacing: 12
    property string addresses

    Process {
        running: true
        command: ["sh", "-c", "ip -4 -brief address | grep -v '^lo'"]
        stdout: StdioCollector { onStreamFinished: root.addresses = text.trim() }
    }

    WifiPanel { width: root.width }
    BtPanel { width: root.width }
    Heading { text: "Addresses" }
    Label { width: parent.width; text: root.addresses || "Not connected" }
    ListRow {
        width: parent.width
        glyph: "tune"
        title: "Advanced network settings"
        onClicked: Quickshell.execDetached([Config.terminal, "-e", "nmtui"])
    }
}
