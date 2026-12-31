import QtQuick
import qs.components
import qs.config
import qs.services

Rectangle {
    id: root
    property bool shown
    readonly property var pages: [
        { title: "Appearance", glyph: "palette", file: "Appearance" },
        { title: "Display", glyph: "monitor", file: "Display" },
        { title: "Sound", glyph: "volume_up", file: "Sound" },
        { title: "Keyboard", glyph: "keyboard", file: "Keyboard" },
        { title: "Mouse", glyph: "mouse", file: "Mouse" },
        { title: "Gestures", glyph: "swipe", file: "Trackpad" },
        { title: "Network", glyph: "language", file: "Network" },
        { title: "Privacy & Security", glyph: "shield", file: "Privacy" },
        { title: "Users", glyph: "person", file: "Users" },
        { title: "About", glyph: "info", file: "About" }
    ]

    radius: 28
    color: Theme.cream
    border.color: Theme.caramel
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.88
    visible: opacity > 0
    enabled: shown
    Behavior on opacity { Anim { duration: 240 } }
    Behavior on scale { Spring {} }

    MouseArea { anchors.fill: parent }

    Row {
        x: 24; y: 18
        spacing: 12
        Icon { glyph: "settings"; size: 24 }
        Label { text: "Settings"; font.pixelSize: 17; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
    }
    Btn {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 14
        width: 32; height: 32
        onClicked: Ui.close()
        Icon { anchors.centerIn: parent; glyph: "close" }
    }

    Flickable {
        x: 14; y: 60
        width: 210
        height: parent.height - 72
        contentHeight: nav.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Rectangle {
            width: 210; height: 44; radius: 14
            y: Ui.page * 48
            color: Theme.latte
            Behavior on y { SpringAnimation { spring: 4; damping: 0.3 } }
        }
        Column {
            id: nav
            spacing: 4
            Repeater {
                model: root.pages
                Btn {
                    id: item
                    required property var modelData
                    required property int index
                    width: 210; height: 44; radius: 14
                    hoverScale: 1.02
                    hover: Ui.page === index ? Theme.clear : Theme.surface
                    onClicked: Ui.page = item.index
                    Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; glyph: item.modelData.glyph }
                    Label { x: 52; anchors.verticalCenter: parent.verticalCenter; text: item.modelData.title; font.pixelSize: 14 }
                }
            }
        }
    }

    Rectangle {
        x: 236; y: 60
        width: parent.width - 242
        height: parent.height - 66
        radius: 20
        color: Theme.surface

        Flickable {
            id: scroll
            anchors.fill: parent
            anchors.margins: 1
            contentHeight: body.height + 48
            clip: true
            boundsBehavior: Flickable.DragOverBounds

            Column {
                id: body
                x: 28; y: 18
                width: scroll.width - 56
                spacing: 10
                transform: Translate { id: slide }
                Label { text: root.pages[Ui.page].title; font.pixelSize: 22; font.weight: Font.Bold }
                Loader {
                    width: parent.width
                    active: root.shown || root.visible
                    source: Qt.resolvedUrl("settings/" + root.pages[Ui.page].file + ".qml")
                }
            }
        }
    }

    Spring { id: enter; target: slide; property: "y"; from: 40; to: 0 }
    Connections {
        target: Ui
        function onPageChanged() { scroll.contentY = 0; enter.restart() }
    }
}
