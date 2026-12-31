 import QtQuick
import qs.components
import qs.config
import qs.services

Rectangle {
    id: root
    property bool shown
    property int activeId
    property var menuEntry: null

    radius: 28
    color: Theme.cream
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.92
    visible: opacity > 0
    enabled: shown
    Behavior on opacity { Anim { duration: 280 } }
    Behavior on scale { Spring {} }

    onShownChanged: if (shown) {
        field.text = ""
        menuEntry = null
        Qt.callLater(() => field.input.forceActiveFocus())
    }

    MouseArea { anchors.fill: parent; onClicked: root.menuEntry = null }

    Field {
        id: field
        x: 24; y: 24
        width: parent.width - 48
        hint: "Search apps..."
        onAccepted: Apps.launch(grid.model[0])
    }

    GridView {
        id: grid
        anchors.top: field.bottom
        anchors.topMargin: 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.floor((parent.width - 48) / cellWidth) * cellWidth
        cellWidth: 120
        cellHeight: 112
        clip: true
        model: Apps.search(field.text)
        delegate: Item {
            id: cell
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight
            Btn {
                anchors.fill: parent
                anchors.margins: 5
                radius: 18
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) root.menuEntry = cell.modelData
                    else Apps.launch(cell.modelData)
                }
                AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 12; entry: cell.modelData; size: 44 }
                Label {
                    x: 6; y: 68
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.name
                    font.pixelSize: 12
                }
            }
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 260
        height: menu.height + 24
        radius: 20
        color: Theme.surface
        border.color: Theme.caramel
        visible: root.menuEntry !== null
        MouseArea { anchors.fill: parent }

        Column {
            id: menu
            x: 12; y: 12
            width: 236
            spacing: 4
            Label { text: root.menuEntry?.name ?? ""; width: parent.width; font.weight: Font.Bold }
            ListRow {
                width: parent.width
                glyph: "keep"
                title: root.menuEntry && Store.has(Store.pins[root.activeId], root.menuEntry)
                    ? "Unpin from tab" : "Pin to tab"
                onClicked: {
                    Store.togglePin(root.activeId, root.menuEntry)
                    root.menuEntry = null
                }
            }
            ListRow {
                width: parent.width
                glyph: "toolbar"
                title: root.menuEntry && Store.has(Store.barPins, root.menuEntry)
                    ? "Unpin from bar" : "Pin to bar"
                onClicked: {
                    Store.toggleBar(root.menuEntry)
                    root.menuEntry = null
                }
            }
        }
    }
}
