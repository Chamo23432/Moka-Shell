import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    color: Theme.cream

    Image {
        anchors.fill: parent
        source: Prefs.get("wallpaper", "") ? "file://" + encodeURI(Prefs.get("wallpaper", "")) : Qt.resolvedUrl("../assets/wallpaper.png")
        fillMode: Image.PreserveAspectCrop
    }
}
