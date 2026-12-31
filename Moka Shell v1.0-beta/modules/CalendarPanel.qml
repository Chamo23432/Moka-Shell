import QtQuick
import qs.components
import qs.config

Column {
    id: root
    width: 288
    spacing: 8
    property int offset: 0
    readonly property date today: new Date()
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: month.getDay()
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()

    function turn(step) {
        offset += step
        slide.from = step * 90
        slide.restart()
    }

    Item {
        width: parent.width; height: 28
        Btn {
            width: 28; height: 28
            onClicked: root.turn(-1)
            Icon { anchors.centerIn: parent; glyph: "chevron_left" }
        }
        Label { anchors.centerIn: parent; text: Qt.formatDate(root.month, "MMMM yyyy"); font.weight: Font.Bold }
        Btn {
            anchors.right: parent.right
            width: 28; height: 28
            onClicked: root.turn(1)
            Icon { anchors.centerIn: parent; glyph: "chevron_right" }
        }
    }

    Grid {
        columns: 7
        transform: Translate { id: shift }
        Repeater {
            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
            Label {
                required property string modelData
                width: 41; height: 22
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.mocha
            }
        }
        Repeater {
            model: 42
            Rectangle {
                id: cell
                required property int index
                readonly property int day: index - root.lead + 1
                readonly property bool isToday: root.offset === 0 && day === root.today.getDate()
                width: 41; height: 30; radius: 15
                color: isToday ? Theme.mocha : "transparent"
                Enter { id: pop; target: cell; delay: (cell.index % 7 + Math.floor(cell.index / 7)) * 35 }
                onVisibleChanged: if (visible) pop.restart()
                Component.onCompleted: pop.start()
                Connections { target: root; function onOffsetChanged() { pop.restart() } }
                Label {
                    anchors.centerIn: parent
                    text: cell.day > 0 && cell.day <= root.days ? cell.day : ""
                    color: cell.isToday ? Theme.surface : Theme.espresso
                }
            }
        }
    }
    Spring { id: slide; target: shift; property: "x"; to: 0 }
}
