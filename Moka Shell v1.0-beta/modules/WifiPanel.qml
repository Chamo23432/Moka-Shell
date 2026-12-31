import QtQuick
import Quickshell.Networking
import qs.components
import qs.services

Column {
    id: root
    width: 288
    spacing: 8
    property var asking: null

    Component.onCompleted: if (System.wifi) System.wifi.scannerEnabled = true
    Component.onDestruction: if (System.wifi) System.wifi.scannerEnabled = false

    Item {
        width: parent.width; height: 26
        Label { text: "Wi-Fi"; font.pixelSize: 16; font.weight: Font.Bold }
        Toggle {
            anchors.right: parent.right
            checked: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    ListView {
        width: parent.width
        height: Math.min(contentHeight, 240)
        clip: true
        model: [...(System.wifi?.networks.values ?? [])]
            .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
        delegate: ListRow {
            id: net
            required property var modelData
            width: ListView.view.width
            glyph: modelData.signalStrength > 0.6 ? "wifi" : "wifi_2_bar"
            title: modelData.name
            note: modelData.connected ? "Connected" : modelData.stateChanging ? "Connecting..."
                : modelData.known ? "Saved" : ""
            onClicked: {
                const n = net.modelData
                if (n.connected) n.disconnect()
                else if (n.known || n.security === WifiSecurityType.Open) n.connect()
                else root.asking = n
            }
        }
    }

    Field {
        width: parent.width
        visible: root.asking !== null
        secret: true
        hint: "Password for " + (root.asking?.name ?? "")
        onVisibleChanged: if (visible) input.forceActiveFocus()
        onAccepted: {
            root.asking.connectWithPsk(text)
            text = ""
            root.asking = null
        }
    }
}
