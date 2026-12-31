import QtQuick
import qs.components
import qs.services

Column {
    width: 288
    spacing: 6
    readonly property real seconds: System.charging ? System.battery.timeToFull : System.battery.timeToEmpty

    Label { text: "Battery  " + System.percent + "%"; font.pixelSize: 16; font.weight: Font.Bold }
    Label { text: System.charging ? "Charging" : "Not charging" }
    Label {
        visible: seconds > 0
        text: Math.floor(seconds / 3600) + " h " + Math.floor(seconds % 3600 / 60) + " min "
            + (System.charging ? "until full" : "left")
    }
}
