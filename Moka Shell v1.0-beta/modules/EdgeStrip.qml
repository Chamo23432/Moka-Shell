import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "moka-edge"

    readonly property bool up: Touch.shown && Touch.screenName === screen.name
    readonly property bool side: Touch.zone !== "top"
    readonly property string style: Prefs.get("gestureStyle", "bouncy")
    readonly property int speed: style === "snappy" ? 240 : style === "smooth" ? 380 : 460
    readonly property real bounce: style === "snappy" ? 1.0 : style === "smooth" ? 0.4 : 1.9
    readonly property real magnify: Prefs.get("gestureZoom", 0.7)
    readonly property real spread: Prefs.get("gestureSpread", 2)
    readonly property real base: Math.min(Prefs.get("gestureSize", 46),
        ((side ? height - 140 : width - 140)) / Math.max(1, Touch.items.length * 1.35))
    property Item chosenItem: null
    property real reveal: 0
    visible: up || reveal > 0.001

    Item {
        states: State {
            name: "open"
            when: win.up
            PropertyChanges { win.reveal: 1 }
        }
        transitions: [
            Transition {
                to: "open"
                NumberAnimation { property: "reveal"; duration: win.speed; easing.type: Easing.OutBack; easing.overshoot: win.bounce }
            },
            Transition {
                from: "open"
                NumberAnimation { property: "reveal"; duration: 230; easing.type: Easing.InCubic }
            }
        ]
    }

    Rectangle {
        id: card
        width: grid.width + 20
        height: grid.height + 20
        radius: 24
        color: Theme.cream
        border.color: Theme.latte
        opacity: Math.max(0, Math.min(1, win.reveal * 1.8))
        x: Touch.zone === "left" ? -width + (width + 10) * win.reveal
            : Touch.zone === "right" ? win.width - (width + 10) * win.reveal
            : (win.width - width) / 2
        y: win.side ? Theme.barH + (win.height - Theme.barH - height) / 2
            : -height + (height + Theme.barH + 10) * win.reveal
        transform: Scale {
            origin.x: Touch.zone === "left" ? 0 : Touch.zone === "right" ? card.width : card.width / 2
            origin.y: win.side ? card.height / 2 : 0
            xScale: win.side ? 0.4 + 0.6 * win.reveal : 0.65 + 0.35 * win.reveal
            yScale: win.side ? 0.65 + 0.35 * win.reveal : 0.4 + 0.6 * win.reveal
        }

        Grid {
            id: grid
            x: 10; y: 10
            columns: win.side ? 1 : Math.max(1, Touch.items.length)
            spacing: 8
            horizontalItemAlignment: Touch.zone === "left" ? Grid.AlignLeft
                : Touch.zone === "right" ? Grid.AlignRight : Grid.AlignHCenter
            verticalItemAlignment: win.side ? Grid.AlignVCenter : Grid.AlignTop

            Repeater {
                model: Touch.items
                Rectangle {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property real near: Math.max(0, 1 - Math.abs(index - Touch.cursor) / win.spread)
                    readonly property bool chosen: index === Touch.selected
                    property bool born: false
                    property real pop: born && win.up ? 1 : 0
                    property real dim: Touch.firing && !chosen ? 0.25 : 1
                    property real size: win.base * (1 + win.magnify * near * near)
                        + (chosen && Touch.firing ? 20 : 0)

                    width: size
                    height: size
                    radius: size * 0.3
                    color: chosen ? Theme.latte : Theme.surface
                    border.width: chosen ? 2 : 0
                    border.color: Theme.accent
                    scale: 0.2 + 0.8 * pop
                    opacity: Math.max(0, Math.min(1, pop)) * dim
                    transform: Translate {
                        x: Touch.zone === "left" ? -28 * (1 - cell.pop)
                            : Touch.zone === "right" ? 28 * (1 - cell.pop) : 0
                        y: win.side ? 0 : -28 * (1 - cell.pop)
                    }

                    Behavior on size { SpringAnimation { spring: 5; damping: 0.3; epsilon: 0.2 } }
                    Behavior on dim { Anim { duration: 200 } }
                    Behavior on pop {
                        SequentialAnimation {
                            PauseAnimation { duration: win.up ? Math.abs(cell.index - Touch.cursor) * 28 : 0 }
                            NumberAnimation {
                                duration: win.up ? win.speed : 180
                                easing.type: win.up ? Easing.OutBack : Easing.InCubic
                                easing.overshoot: win.bounce
                            }
                        }
                    }
                    onChosenChanged: if (chosen) win.chosenItem = cell
                    Component.onCompleted: {
                        if (chosen) win.chosenItem = cell
                        Qt.callLater(() => cell.born = true)
                    }

                    AppIcon {
                        anchors.centerIn: parent
                        visible: cell.modelData.kind === "app"
                        entry: cell.modelData.entry
                        size: 64
                        scale: cell.size * 0.62 / 64
                    }
                    Icon {
                        anchors.centerIn: parent
                        visible: cell.modelData.kind !== "app"
                        glyph: cell.modelData.glyph ?? ""
                        size: 40
                        scale: cell.size * 0.5 / 40
                    }
                }
            }
        }
    }

    Rectangle {
        visible: Prefs.get("gestureLabels", true)
        width: caption.width + 24
        height: 30
        radius: 15
        color: Theme.espresso
        opacity: card.opacity
        scale: 0.6 + 0.4 * win.reveal
        x: Touch.zone === "left" ? card.x + card.width + 8
            : Touch.zone === "right" ? card.x - width - 8
            : (win.width - width) / 2
        y: win.side && win.chosenItem
            ? card.y + 10 + win.chosenItem.y + (win.chosenItem.height - height) / 2
            : card.y + card.height + 8
        Behavior on width { Spring {} }
        Label {
            id: caption
            anchors.centerIn: parent
            text: Touch.current?.label ?? ""
            color: Theme.cream
            font.weight: Font.DemiBold
        }
    }
}
