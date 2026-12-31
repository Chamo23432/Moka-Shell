import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property bool shown
    property string screenName
    opacity: shown ? 1 : 0
    visible: opacity > 0
    enabled: shown
    Behavior on opacity { Anim { duration: 260 } }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var kinds: ({
        stack: stack, cookie: cookie, glance: glance, weather: weather, battery: battery,
        media: media, calendar: calendar, cup: cup, brew: brew, note: note
    })

    Repeater {
        model: Desk.items
        Item {
            id: holder
            required property real uid
            required property string type
            required property real px
            required property real py
            property bool born: false
            required property int index
            transform: Translate { id: fall }
            onVisibleChanged: if (visible) land.restart()
            SequentialAnimation {
                id: land
                PropertyAction { target: fall; property: "y"; value: -500 }
                PauseAnimation { duration: holder.index * 90 }
                NumberAnimation { target: fall; property: "y"; to: 0; duration: 1000; easing.type: Easing.OutBounce }
            }
            width: Desk.info(type)?.w ?? 100
            height: Desk.info(type)?.h ?? 100
            x: Math.min(px * root.width, root.width - width)
            y: Math.min(py * root.height, root.height - height)
            scale: drag.drag.active ? 1.05 : born ? 1 : 0.6
            opacity: born ? 1 : 0
            Behavior on scale { Spring {} }
            Behavior on opacity { Anim {} }
            Component.onCompleted: Qt.callLater(() => holder.born = true)

            MouseArea {
                id: drag
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                drag.target: holder
                drag.minimumX: 0; drag.minimumY: 0
                drag.maximumX: root.width - holder.width
                drag.maximumY: root.height - holder.height
                onClicked: mouse => { if (mouse.button === Qt.RightButton) Desk.remove(holder.uid) }
                onReleased: {
                    const nx = holder.x / root.width
                    const ny = holder.y / root.height
                    if (Math.abs(nx - holder.px) + Math.abs(ny - holder.py) < 0.002) return
                    Desk.place(holder.uid, nx, ny)
                    holder.x = Qt.binding(() => Math.min(holder.px * root.width, root.width - holder.width))
                    holder.y = Qt.binding(() => Math.min(holder.py * root.height, root.height - holder.height))
                }
            }
            Loader { anchors.fill: parent; sourceComponent: root.kinds[holder.type] }
        }
    }

    component Face: Rectangle { color: Theme.surface; radius: 32 }

    Component {
        id: stack
        Face {
            radius: 48
            Column {
                anchors.centerIn: parent
                spacing: -18
                Label { text: Qt.formatDateTime(clock.date, "hh"); font.pixelSize: 84; font.weight: Font.Black }
                Label { text: Qt.formatDateTime(clock.date, "mm"); font.pixelSize: 84; font.weight: Font.Black; color: Theme.caramel }
            }
        }
    }
    Component {
        id: cookie
        Item {
            Repeater {
                model: 12
                Rectangle {
                    required property int index
                    width: 54; height: 54; radius: 27
                    color: Theme.latte
                    x: 95 - 27 + 68 * Math.cos(index * Math.PI / 6)
                    y: 95 - 27 + 68 * Math.sin(index * Math.PI / 6)
                }
            }
            Rectangle { anchors.centerIn: parent; width: 142; height: 142; radius: 71; color: Theme.latte }
            Rectangle {
                x: 90; y: 95 - height; width: 10; height: 46; radius: 5; color: Theme.espresso
                transformOrigin: Item.Bottom
                rotation: (clock.hours % 12 + clock.minutes / 60) * 30
            }
            Rectangle {
                x: 92; y: 95 - height; width: 6; height: 70; radius: 3; color: Theme.mocha
                transformOrigin: Item.Bottom
                rotation: clock.minutes * 6
            }
            Rectangle { anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: Theme.espresso }
        }
    }
    Component {
        id: glance
        Face {
            Column {
                anchors.centerIn: parent
                spacing: 4
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "dddd, MMM d"); font.pixelSize: 22 }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: [System.hasBattery ? System.percent + "% battery" : "", Desk.weather.split("|")[0]].filter(t => t).join("  ·  ")
                    color: Theme.mocha
                }
            }
        }
    }
    Component {
        id: weather
        Face {
            radius: 55
            readonly property var parts: Desk.weather.split("|")
            Column {
                anchors.centerIn: parent
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: parts[0] || "--"; font.pixelSize: 36; font.weight: Font.Bold }
                Label { width: 200; horizontalAlignment: Text.AlignHCenter; text: parts[1] ?? "No weather yet" }
                Label { width: 200; horizontalAlignment: Text.AlignHCenter; text: parts[2] ?? ""; color: Theme.mocha; font.pixelSize: 11 }
            }
        }
    }
    Component {
        id: battery
        Face {
            radius: 70
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "transparent"; strokeColor: Theme.latte; strokeWidth: 12
                    PathAngleArc { centerX: 70; centerY: 70; radiusX: 52; radiusY: 52; startAngle: 0; sweepAngle: 360 }
                }
                ShapePath {
                    fillColor: "transparent"; strokeColor: Theme.accent; strokeWidth: 12; capStyle: ShapePath.RoundCap
                    PathAngleArc { centerX: 70; centerY: 70; radiusX: 52; radiusY: 52; startAngle: -90; sweepAngle: 3.6 * System.percent }
                }
            }
            Label { anchors.centerIn: parent; text: System.percent + "%"; font.pixelSize: 24; font.weight: Font.Bold }
        }
    }
    Component {
        id: media
        Face {
            Column {
                anchors.centerIn: parent
                spacing: 8
                Label { width: 260; horizontalAlignment: Text.AlignHCenter; text: Touch.player?.trackTitle || "Nothing playing"; font.weight: Font.Bold }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 14
                    Btn {
                        width: 44; height: 44; base: Theme.latte
                        onClicked: if (Touch.player?.canGoPrevious) Touch.player.previous()
                        Icon { anchors.centerIn: parent; glyph: "skip_previous" }
                    }
                    Btn {
                        width: 64; height: 44; radius: 16; base: Theme.accent; hover: Theme.accent
                        onClicked: if (Touch.player?.canTogglePlaying) Touch.player.togglePlaying()
                        Icon { anchors.centerIn: parent; glyph: Touch.player?.isPlaying ? "pause" : "play_arrow"; color: Theme.onAccent }
                    }
                    Btn {
                        width: 44; height: 44; base: Theme.latte
                        onClicked: if (Touch.player?.canGoNext) Touch.player.next()
                        Icon { anchors.centerIn: parent; glyph: "skip_next" }
                    }
                }
            }
        }
    }
    Component {
        id: calendar
        Face {
            Loader { x: 16; y: 16; source: Qt.resolvedUrl("CalendarPanel.qml") }
        }
    }
    Component {
        id: cup
        Face {
            Repeater {
                model: 3
                Rectangle {
                    id: steam
                    required property int index
                    x: 50 + index * 18; y: 20; width: 6; height: 26; radius: 3
                    color: Theme.caramel
                    visible: System.charging
                    SequentialAnimation on opacity {
                        running: System.charging && root.visible
                        loops: Animation.Infinite
                        PauseAnimation { duration: steam.index * 250 }
                        NumberAnimation { from: 0.2; to: 1; duration: 700 }
                        NumberAnimation { to: 0.2; duration: 700 }
                    }
                }
            }
            Rectangle { x: 100; y: 72; width: 32; height: 36; radius: 16; color: "transparent"; border.width: 6; border.color: Theme.espresso }
            Rectangle {
                x: 30; y: 56; width: 80; height: 74; radius: 18
                color: Theme.cream; border.width: 4; border.color: Theme.espresso
                Rectangle {
                    x: 10; width: 60; radius: 8
                    height: Math.max(6, 58 * System.percent / 100)
                    y: 66 - height
                    color: Theme.mocha
                }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; y: 140; text: System.percent + "%"; font.weight: Font.Bold }
        }
    }
    Component {
        id: brew
        Face {
            Column {
                anchors.centerIn: parent
                spacing: 6
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Math.floor(Desk.brewLeft / 60) + ":" + String(Desk.brewLeft % 60).padStart(2, "0")
                    font.pixelSize: 34; font.weight: Font.Bold
                }
                Chips {
                    width: 180
                    options: [{ label: "4m", value: 240 }, { label: "15m", value: 900 }, { label: "25m", value: 1500 }]
                    current: Desk.brewSet
                    onPicked: value => Desk.setBrew(value / 60)
                }
                Btn {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 90; height: 30; base: Theme.latte
                    onClicked: Desk.brewing = !Desk.brewing
                    Label { anchors.centerIn: parent; text: Desk.brewing ? "Pause" : "Brew" }
                }
            }
        }
    }
    Component {
        id: note
        Rectangle {
            color: Theme.latte
            radius: 24
            TextEdit {
                id: edit
                anchors.fill: parent
                anchors.margins: 16
                clip: true
                wrapMode: TextEdit.Wrap
                color: Theme.espresso
                font.family: Theme.font
                font.pixelSize: 14
                text: Prefs.get("note", "")
                onTextChanged: if (activeFocus) Prefs.set("note", text)
                TapHandler {
                    onTapped: {
                        Ui.open("note", root.screenName)
                        Qt.callLater(() => edit.forceActiveFocus())
                    }
                }
            }
            Label { x: 16; y: 16; visible: edit.text === ""; text: "Write a coffee note..."; color: Theme.mocha }
        }
    }
}
