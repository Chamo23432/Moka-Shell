import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

WlSessionLock {
    locked: Lock.locked

    WlSessionLockSurface {
        color: "#F1D9BE"

        Item {
            id: page
            anchors.fill: parent
            readonly property real u: Math.min(width / 1672, height / 941)
            readonly property color ink: "#543522"
            readonly property string time: Qt.formatDateTime(clock.date, "h:mm AP")
            property string menu: ""
            property bool born: false
            Component.onCompleted: {
                Qt.callLater(() => born = true)
                password.forceActiveFocus()
            }

            SystemClock { id: clock; precision: SystemClock.Minutes }
            ListModel { id: typed }

            Image {
                anchors.fill: parent
                source: Prefs.get("wallpaper", "") ? "file://" + encodeURI(Prefs.get("wallpaper", "")) : Qt.resolvedUrl("../assets/wallpaper.png")
                fillMode: Image.PreserveAspectCrop
                scale: Lock.unlocking ? 1.2 : page.born ? 1 : 1.3
                Behavior on scale { NumberAnimation { duration: 1200; easing.type: Easing.OutCubic } }
            }

            Repeater {
                model: 7
                Bean {
                    id: drift
                    required property int index
                    size: (22 + (index % 3) * 10) * page.u
                    x: page.width * [0.1, 0.22, 0.34, 0.66, 0.74, 0.86, 0.94][index]
                    y: page.height + 40
                    opacity: 0.35
                    SequentialAnimation {
                        running: true
                        PauseAnimation { duration: drift.index * 1400 }
                        SequentialAnimation {
                            loops: Animation.Infinite
                            ParallelAnimation {
                                NumberAnimation { target: drift; property: "y"; from: page.height + 40; to: -60; duration: 11000 + drift.index * 900 }
                                NumberAnimation { target: drift; property: "rotation"; from: 0; to: 360; duration: 11000 + drift.index * 900 }
                            }
                        }
                    }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: { page.menu = ""; password.forceActiveFocus() } }

            Item {
                id: center
                width: parent.width
                y: Lock.unlocking ? -page.height * 0.7 : page.height * 0.21
                opacity: Lock.unlocking ? 0 : 1
                Behavior on y { NumberAnimation { duration: 620; easing.type: Easing.InBack; easing.overshoot: 1.6 } }
                Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InCubic } }

                Repeater {
                    model: [-1, 1]
                    Rectangle {
                        required property int modelData
                        width: page.born ? 185 * page.u : 0
                        height: 2
                        y: 50 * page.u
                        x: page.width / 2 + (modelData < 0 ? -90 * page.u - width : 90 * page.u)
                        color: "#D8B596"
                        Behavior on width { SequentialAnimation {
                            PauseAnimation { duration: 450 }
                            NumberAnimation { duration: 700; easing.type: Easing.OutBack }
                        } }
                    }
                }

                Item {
                    id: drop
                    width: 100 * page.u; height: width
                    x: page.width / 2 - width / 2
                    y: page.born ? 0 : -page.height * 0.5
                    Behavior on y { NumberAnimation { duration: 1100; easing.type: Easing.OutBounce } }
                    Bean {
                        id: bean
                        size: drop.width
                        rotation: page.born ? 40 : -500
                        Behavior on rotation { NumberAnimation { duration: 1200; easing.type: Easing.OutCubic } }
                        scale: Lock.busy ? 1.25 : 1
                        Behavior on scale { Spring {} }
                        transform: Translate {
                            SequentialAnimation on y {
                                loops: Animation.Infinite
                                NumberAnimation { to: -10; duration: 1400; easing.type: Easing.InOutSine }
                                NumberAnimation { to: 0; duration: 1400; easing.type: Easing.InOutSine }
                            }
                        }
                    }
                }

                Row {
                    id: digits
                    y: 110 * page.u
                    anchors.horizontalCenter: parent.horizontalCenter
                    Repeater {
                        model: page.time.length
                        Text {
                            id: digit
                            required property int index
                            text: page.time.charAt(index)
                            color: page.ink
                            font.family: Theme.font
                            font.pixelSize: 135 * page.u
                            font.weight: Font.DemiBold
                            transform: Translate { id: fall }
                            onTextChanged: flip.restart()
                            Component.onCompleted: flip.start()
                            SequentialAnimation {
                                id: flip
                                PropertyAction { target: digit; property: "opacity"; value: 0 }
                                PauseAnimation { duration: 150 + digit.index * 80 }
                                ParallelAnimation {
                                    NumberAnimation { target: digit; property: "opacity"; to: 1; duration: 200 }
                                    NumberAnimation { target: fall; property: "y"; from: -90; to: 0; duration: 700; easing.type: Easing.OutBack; easing.overshoot: 2.6 }
                                }
                            }
                        }
                    }
                }

                Text {
                    id: day
                    y: 285 * page.u
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(clock.date, "dddd, MMMM d, yyyy")
                    color: "#80563C"
                    font.family: Theme.font
                    font.pixelSize: 40 * page.u
                    Enter { target: day; delay: 800; running: true }
                }

                Rectangle {
                    id: pill
                    y: 378 * page.u
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: page.born ? 662 * page.u : 88 * page.u
                    height: 88 * page.u
                    radius: height / 2
                    color: wrong.running ? "#A0B68A68" : "#60FFF3E4"
                    border.color: "#B0FFF3E4"
                    scale: page.born ? 1 : 0
                    transform: Translate { id: shake }
                    Behavior on color { ColorAnimation { duration: 200 } }
                    Behavior on width { SequentialAnimation {
                        PauseAnimation { duration: 700 }
                        NumberAnimation { duration: 800; easing.type: Easing.OutBack; easing.overshoot: 1.5 }
                    } }
                    Behavior on scale { SequentialAnimation {
                        PauseAnimation { duration: 450 }
                        NumberAnimation { duration: 500; easing.type: Easing.OutBack; easing.overshoot: 2.5 }
                    } }
                    clip: true

                    Icon { x: 36 * page.u; anchors.verticalCenter: parent.verticalCenter; glyph: Lock.unlocking ? "lock_open" : "lock"; size: 38 * page.u; color: page.ink }
                    TextInput {
                        id: password
                        anchors.fill: parent
                        anchors.leftMargin: 94 * page.u
                        anchors.rightMargin: 100 * page.u
                        echoMode: TextInput.Password
                        color: "transparent"
                        selectionColor: "transparent"
                        selectedTextColor: "transparent"
                        cursorDelegate: Item {}
                        onTextChanged: {
                            while (typed.count < text.length) typed.append({})
                            while (typed.count > text.length) typed.remove(typed.count - 1)
                        }
                        onAccepted: Lock.submit(text)
                    }
                    Row {
                        x: password.x
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6 * page.u
                        Repeater {
                            model: typed
                            Item {
                                width: 24 * page.u; height: width
                                Bean {
                                    id: dot
                                    size: parent.width
                                    Enter { target: dot; running: true }
                                }
                            }
                        }
                    }
                    Label {
                        x: password.x
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: password.text === "" ? 1 : 0
                        Behavior on opacity { Anim { duration: 200 } }
                        text: "Enter your password..."
                        color: "#80563C"
                        font.pixelSize: 23 * page.u
                    }
                    Btn {
                        anchors.right: parent.right
                        anchors.rightMargin: 12 * page.u
                        anchors.verticalCenter: parent.verticalCenter
                        width: 64 * page.u; height: width
                        base: "#80563C"; hover: page.ink
                        hoverScale: 1.15
                        onClicked: Lock.submit(password.text)
                        Icon {
                            id: arrow
                            anchors.centerIn: parent
                            glyph: Lock.busy ? "progress_activity" : Lock.unlocking ? "check" : "arrow_forward"
                            size: 34 * page.u
                            color: "#F7E5D0"
                            RotationAnimation on rotation {
                                running: Lock.busy
                                loops: Animation.Infinite
                                from: 0; to: 360; duration: 700
                                onRunningChanged: if (!running) arrow.rotation = 0
                            }
                        }
                    }
                }

                Text {
                    y: 485 * page.u
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Lock.message
                    color: page.ink
                    font.family: Theme.font
                    font.pixelSize: 16
                    scale: text ? 1 : 0
                    Behavior on scale { Spring { overshoot: 3 } }
                }
            }

            SequentialAnimation {
                id: wrong
                NumberAnimation { target: shake; property: "x"; to: -40; duration: 60 }
                NumberAnimation { target: shake; property: "x"; to: 34; duration: 80 }
                NumberAnimation { target: shake; property: "x"; to: -24; duration: 80 }
                NumberAnimation { target: shake; property: "x"; to: 14; duration: 80 }
                NumberAnimation { target: shake; property: "x"; to: 0; duration: 220; easing.type: Easing.OutBack }
            }
            Connections {
                target: Lock
                function onFailed() { password.text = ""; wrong.restart() }
            }

            component Corner: Btn {
                property string glyph
                property bool open
                width: 64 * page.u; height: width
                y: Lock.unlocking || !page.born ? page.height + 20 : page.height - height - 32 * page.u
                base: "#80B68A68"; hover: "#80563C"
                hoverScale: 1.2
                Behavior on y { SequentialAnimation {
                    PauseAnimation { duration: 600 }
                    NumberAnimation { duration: 700; easing.type: Easing.OutBack; easing.overshoot: 2 }
                } }
                Icon {
                    anchors.centerIn: parent
                    glyph: parent.glyph
                    size: 34 * page.u
                    color: "#FFF3E4"
                    rotation: parent.open ? 180 : 0
                    Behavior on rotation { Spring { duration: 600 } }
                }
            }
            Corner {
                x: 38 * page.u
                glyph: "power_settings_new"
                open: page.menu === "power"
                onClicked: page.menu = open ? "" : "power"
            }
            Corner {
                x: page.width - width - 32 * page.u
                glyph: "settings"
                open: page.menu === "options"
                onClicked: page.menu = open ? "" : "options"
            }

            Rectangle {
                property string kind: "power"
                readonly property string wanted: page.menu
                onWantedChanged: if (wanted) kind = wanted
                x: kind === "power" ? 30 : page.width - width - 30
                y: page.height - height - 110 * page.u
                width: 240
                height: (kind === "power" ? powers.height : options.height) + 20
                radius: 22
                color: Theme.cream
                scale: page.menu ? 1 : 0.3
                opacity: page.menu ? 1 : 0
                visible: opacity > 0
                enabled: page.menu !== ""
                transformOrigin: kind === "power" ? Item.BottomLeft : Item.BottomRight
                Behavior on scale { Spring { duration: 520; overshoot: 2.2 } }
                Behavior on opacity { Anim { duration: 200 } }
                MouseArea { anchors.fill: parent }
                PowerList { id: powers; x: 10; y: 10; width: 220; onLock: true; visible: parent.kind === "power" }
                Column {
                    id: options
                    x: 10; y: 10; width: 220
                    visible: parent.kind === "options"
                    ListRow { width: parent.width; glyph: "dark_mode"; title: "Dark theme"; onClicked: Prefs.set("theme", Theme.dark ? "light" : "dark") }
                    ListRow { width: parent.width; glyph: "bedtime"; title: "Night light"; onClicked: Prefs.set("night", !Prefs.get("night", false)) }
                    ListRow { width: parent.width; glyph: "keyboard"; title: "Next keyboard layout"; onClicked: Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]) }
                }
            }
        }
    }
}
