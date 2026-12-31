pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pam
import qs.services

Singleton {
    id: root
    property bool locked: false
    property bool unlocking: false
    readonly property bool busy: pam.active
    property string message
    property string pending
    signal failed()

    function lock() { Ui.close(); message = ""; unlocking = false; locked = true }
    function submit(password) {
        if (!password || pam.active || unlocking) return
        pending = password
        message = "Checking..."
        if (!pam.start()) { message = "Could not start password check"; failed() }
    }
    Timer { id: leave; interval: 650; onTriggered: { root.locked = false; root.unlocking = false } }

    PamContext {
        id: pam
        config: "login"
        onPamMessage: if (responseRequired) respond(root.pending)
        onCompleted: result => {
            root.pending = ""
            if (result === PamResult.Success) { root.message = "Welcome back"; root.unlocking = true; leave.start() }
            else { root.message = "Wrong password"; root.failed() }
        }
        onError: { root.pending = ""; root.message = "Password check failed"; root.failed() }
    }
}
