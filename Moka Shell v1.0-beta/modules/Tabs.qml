import QtQuick
import qs.components
import qs.config
import qs.services

Item {
    id: root
    property bool docked
    property int activeId
    property string screenName
    property real available
    property Item current: null
    readonly property real size: docked ? 32 : 44

    function labelWidth(name) { return Math.min(90, Math.ceil(metrics.advanceWidth(name)) + 2) }
    readonly property real fullWidth: {
        const changed = Store.revision
        let w = size
        for (let i = 0; i < Store.count; i++)
            w += labelWidth(Store.tabs.get(i).name) + 56
        return w
    }
    readonly property bool compact: Store.count > Config.labelLimit
        || (docked && (Config.iconOnlyInBar || fullWidth > available))

    width: row.width
    height: size
    Behavior on height { Spring {} }

    FontMetrics {
        id: metrics
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    Rectangle {
        visible: root.current !== null && root.current.isActive
        x: root.current?.x ?? 0
        width: root.current?.width ?? 0
        height: root.height
        radius: height / 2
        color: Theme.latte
        Behavior on x { SpringAnimation { spring: 6; damping: 0.4 } }
    }

    Row {
        id: row
        spacing: 4

        Repeater {
            model: Store.tabs
            Btn {
                id: tab
                required property int wsId
                required property string name
                required property string glyph
                property bool born: false
                readonly property bool isActive: wsId === root.activeId
                readonly property bool closing: wsId === Store.closingId
                readonly property real labelW: root.labelWidth(name)

                width: !born || closing ? 0 : root.compact ? root.size : labelW + 52
                height: root.size
                opacity: born && !closing ? 1 : 0
                clip: true
                base: root.docked || isActive ? Theme.clear : Theme.surface
                hover: isActive ? Theme.clear : Theme.latte
                Behavior on width { Spring { overshoot: 1.3 } }
                Behavior on opacity { Anim { duration: 260 } }

                onIsActiveChanged: if (isActive) root.current = tab
                Component.onCompleted: {
                    if (isActive) root.current = tab
                    Qt.callLater(() => tab.born = true)
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        Ui.editId = tab.wsId
                        Ui.open("edit", root.screenName)
                    } else {
                        Ui.close()
                        Hypr.go(tab.wsId)
                    }
                }

                Row {
                    anchors.centerIn: parent
                    Icon { glyph: tab.glyph; size: 18; anchors.verticalCenter: parent.verticalCenter }
                    Item {
                        width: root.compact ? 0 : tab.labelW + 8
                        height: 20
                        clip: true
                        opacity: root.compact ? 0 : 1
                        Behavior on width { Anim {} }
                        Behavior on opacity { Anim { duration: 220 } }
                        Label {
                            x: 8
                            width: tab.labelW
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.name
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }

        Btn {
            width: Store.count < Config.maxTabs ? root.size : 0
            height: root.size
            visible: width > 0
            base: root.docked ? Theme.clear : Theme.surface
            Behavior on width { Anim {} }
            onClicked: {
                Ui.editId = -1
                Ui.open("edit", root.screenName)
            }
            Icon { anchors.centerIn: parent; glyph: "add" }
        }
    }

    WheelHandler {
        onWheel: event => {
            const i = Store.indexOf(root.activeId)
            const next = Math.max(0, Math.min(Store.count - 1, i + (event.angleDelta.y < 0 ? 1 : -1)))
            if (next !== i) Hypr.go(Store.tabs.get(next).wsId)
        }
    }
}
