import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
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

    readonly property var workspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property int activeId: workspace?.id ?? 1
    readonly property bool desktop: Hypr.isEmpty(activeId)
    readonly property bool busy: Ui.mode !== "" && Ui.screenName === screen.name
    readonly property bool searching: busy && Ui.mode === "search"
    readonly property bool grid: busy && Ui.mode === "apps"
    readonly property bool settings: busy && Ui.mode === "settings"
    readonly property bool home: desktop && !grid && !settings
    readonly property real top: height * 0.24

    visible: busy || !(workspace?.hasFullscreen ?? false)
    WlrLayershell.namespace: "moka-stage"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: busy ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onBusyChanged: if (busy) keys.forceActiveFocus()

    mask: Region {
        regions: [
            Region { item: win.busy || win.home ? catcher : none },
            Region { item: tabs }
        ]
    }

    Item { id: none; width: 0; height: 0 }

    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.close()

        Item {
            id: catcher
            y: Theme.barH
            width: parent.width
            height: parent.height - y
            Rectangle {
                anchors.fill: parent
                color: "#2A190F"
                opacity: win.busy && !win.desktop ? 0.3 : 0
                Behavior on opacity { Anim {} }
            }
            MouseArea {
                anchors.fill: parent
                enabled: win.busy || win.home
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton && win.home) {
                        Ui.menuX = mouse.x
                        Ui.menuY = mouse.y + catcher.y
                        Ui.open("menu", win.screen.name)
                    } else Ui.close()
                }
            }
        }

        Widgets {
            y: Theme.barH
            width: parent.width
            height: parent.height - y
            shown: win.home && !win.searching
            screenName: win.screen.name
        }

        Bookmarks {
            x: (win.width - width) / 2
            y: win.top + 150 + (shown ? 0 : 40)
            shown: win.home && !win.searching
            activeId: win.activeId
            screenName: win.screen.name
            Behavior on y { Spring {} }
        }

        SearchBar {
            x: (win.width - width) / 2
            y: win.searching ? win.height * 0.18 : win.top
            width: Math.min(620, win.width - 60)
            screenName: win.screen.name
            active: win.searching
            opacity: win.searching || win.home ? 1 : 0
            visible: opacity > 0
            Behavior on y { Spring {} }
            Behavior on opacity { Anim { duration: 260 } }
            scale: win.searching || win.home ? 1 : 0.6
            Behavior on scale { Spring {} }
        }

        AllApps {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 20
            width: Math.min(900, win.width - 60)
            height: Math.min(560, win.height - 110)
            shown: win.grid
            activeId: win.activeId
        }

        Settings {
            x: (win.width - width) / 2
            y: Theme.barH + (win.height - Theme.barH - height) / 2
            width: Math.min(940, win.width - 60)
            height: Math.min(620, win.height - Theme.barH - 30)
            shown: win.settings
        }

        Tabs {
            id: tabs
            docked: !win.desktop || win.grid || win.searching || win.settings
            activeId: win.activeId
            screenName: win.screen.name
            available: win.width - 2 * Math.max(340, 150 + Store.barPins.length * 38)
            x: (win.width - width) / 2
            y: docked ? (Theme.barH - height) / 2 : win.top + 78
            Behavior on y { Spring { duration: 420; overshoot: 0.9 } }
        }

        Popups {
            anchors.fill: parent
            screenName: win.screen.name
            activeId: win.activeId
        }
        DesktopMenu { anchors.fill: parent; screenName: win.screen.name }
        Panels { anchors.fill: parent; screenName: win.screen.name }
    }
}
