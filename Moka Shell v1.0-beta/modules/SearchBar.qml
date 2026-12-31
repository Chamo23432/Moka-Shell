import QtQuick
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property bool active
    property string screenName
    readonly property var results: active ? Apps.search(field.text) : []
    height: 56 + (active ? drop.height + 8 : 0)

    onActiveChanged: {
        field.text = ""
        list.currentIndex = 0
        if (active) Qt.callLater(() => field.input.forceActiveFocus())
    }

    Field {
        id: field
        width: parent.width
        height: 56
        hint: "Search anything..."
        onAccepted: Apps.launch(root.results[list.currentIndex])
        input.onTextChanged: list.currentIndex = 0
        input.Keys.onDownPressed: list.incrementCurrentIndex()
        input.Keys.onUpPressed: list.decrementCurrentIndex()

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 96; height: 34; radius: 17
            color: Theme.latte
            Label { anchors.centerIn: parent; text: "Ctrl + Space" }
        }
    }
    MouseArea {
        width: parent.width
        height: 56
        enabled: !root.active
        cursorShape: Qt.IBeamCursor
        onClicked: Ui.open("search", root.screenName)
    }

    Rectangle {
        id: drop
        y: 64
        width: parent.width
        height: root.active ? Math.max(1, Math.min(root.results.length, 6)) * 48 + 16 : 0
        radius: 24
        color: Theme.surface
        clip: true
        visible: height > 0
        Behavior on height { Anim { duration: 320 } }

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 8
            model: root.results
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 180
            highlightResizeDuration: 0
            highlight: Rectangle { radius: 16; color: Theme.latte }
            delegate: Item {
                id: result
                required property var modelData
                width: list.width
                height: 48
                AppIcon { x: 12; anchors.verticalCenter: parent.verticalCenter; entry: result.modelData; size: 28 }
                Label {
                    x: 54
                    width: parent.width - 70
                    anchors.verticalCenter: parent.verticalCenter
                    text: result.modelData.name
                    font.pixelSize: 14
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Apps.launch(result.modelData)
                }
            }
        }
        Label {
            anchors.centerIn: parent
            visible: root.results.length === 0
            text: "No apps found"
        }
    }
}
