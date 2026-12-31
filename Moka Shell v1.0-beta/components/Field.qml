import QtQuick
import qs.config

Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property string hint
    property bool secret: false
    signal accepted()

    height: 40
    radius: height / 2
    color: Theme.surface
    border.width: input.activeFocus ? 2 : 0
    border.color: Theme.caramel

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.espresso
        font.family: Theme.font
        font.pixelSize: 14
        clip: true
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        onAccepted: root.accepted()
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        x: 16
        visible: input.text === ""
        text: root.hint
        color: Theme.caramel
        font.pixelSize: 14
    }
}
