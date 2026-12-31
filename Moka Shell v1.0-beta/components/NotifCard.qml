import QtQuick
import qs.config

Rectangle {
    id: root
    property var note
    property int delay: 0
    property real off: 0
    height: body.height + 24
    radius: 18
    color: Theme.surface
    opacity: 1

    function play() { enter.restart() }
    onVisibleChanged: if (visible) play()
    Component.onCompleted: play()
    Enter { id: enter; target: body; delay: root.delay + 80 }

    transform: Translate { x: root.off }
    Behavior on off { enabled: !swipe.active; Spring {} }
    DragHandler {
        id: swipe
        target: null
        yAxis.enabled: false
        onActiveTranslationChanged: if (active) root.off = activeTranslation.x
        onActiveChanged: if (!active) {
            if (Math.abs(root.off) > 110) root.note?.dismiss()
            else root.off = 0
        }
    }

    Column {
        id: body
        x: 14; y: 12
        width: root.width - 56
        spacing: 3
        Label { width: parent.width; text: root.note?.appName ?? ""; color: Theme.mocha; font.pixelSize: 11 }
        Label { width: parent.width; text: root.note?.summary ?? ""; font.weight: Font.Bold }
        Label {
            width: parent.width
            text: root.note?.body ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            visible: text !== ""
        }
        Row {
            spacing: 6
            Repeater {
                model: root.note?.actions ?? []
                Btn {
                    id: action
                    required property var modelData
                    width: caption.width + 20; height: 28
                    base: Theme.latte
                    onClicked: action.modelData.invoke()
                    Label { id: caption; anchors.centerIn: parent; text: action.modelData.text }
                }
            }
        }
    }
    Btn {
        anchors.right: parent.right
        anchors.margins: 8
        y: 8
        width: 26; height: 26
        onClicked: root.note?.dismiss()
        Icon { anchors.centerIn: parent; glyph: "close"; size: 16 }
    }
}
