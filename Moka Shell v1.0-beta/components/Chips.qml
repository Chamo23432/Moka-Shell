import QtQuick
import qs.config

Flow {
    id: root
    property var options: []
    property var current
    signal picked(var value)
    spacing: 8

    Repeater {
        model: root.options
        Btn {
            id: chip
            required property var modelData
            readonly property bool chosen: root.current == modelData.value
            width: caption.width + 28
            height: 34
            base: chosen ? Theme.accent : Theme.cream
            hover: chosen ? Theme.accent : Theme.latte
            onClicked: root.picked(chip.modelData.value)
            Label {
                id: caption
                anchors.centerIn: parent
                text: chip.modelData.label
                color: chip.chosen ? Theme.onAccent : Theme.espresso
            }
        }
    }
}
