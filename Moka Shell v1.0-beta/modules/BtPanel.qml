import QtQuick
import qs.components
import qs.services

Column {
    width: 288
    spacing: 8

    Component.onDestruction: if (System.bt?.enabled) System.bt.discovering = false

    Item {
        width: parent.width; height: 26
        Label { text: "Bluetooth"; font.pixelSize: 16; font.weight: Font.Bold }
        Toggle {
            anchors.right: parent.right
            checked: System.bt?.enabled ?? false
            onToggled: if (System.bt) System.bt.enabled = !System.bt.enabled
        }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 220)
        clip: true
        model: System.bt?.devices.values ?? []
        delegate: ListRow {
            id: dev
            required property var modelData
            width: ListView.view.width
            glyph: "bluetooth"
            title: modelData.name
            note: modelData.connected ? "Connected" : modelData.paired ? "Paired" : "New"
            onClicked: {
                const d = dev.modelData
                if (d.connected) d.disconnect()
                else if (d.paired) d.connect()
                else d.pair()
            }
        }
    }

    ListRow {
        width: parent.width
        visible: System.bt?.enabled ?? false
        glyph: "search"
        title: System.bt?.discovering ? "Stop scanning" : "Scan for devices"
        onClicked: System.bt.discovering = !System.bt.discovering
    }
}
