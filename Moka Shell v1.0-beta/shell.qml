//@ pragma IconTheme Papirus
import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules
import qs.services

ShellRoot {
    Variants { model: Quickshell.screens; Wallpaper {} }
    Variants { model: Quickshell.screens; StatusBar {} }
    Variants { model: Quickshell.screens; Stage {} }
    Variants { model: Quickshell.screens; EdgeStrip {} }
    Variants { model: Quickshell.screens; Toasts {} }
    LockScreen {}

    IpcHandler {
        target: "moka"
        function search(): void { Ui.toggle("search", Hypr.focusedScreen()) }
        function apps(): void { Ui.toggle("apps", Hypr.focusedScreen()) }
        function close(): void { Ui.close() }
        function lock(): void { Lock.lock() }
    }
}
