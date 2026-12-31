import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root
    width: 288
    spacing: 12
    readonly property bool creating: Ui.editId < 0
    property string glyph: "coffee"

    function load() {
        const i = Store.indexOf(Ui.editId)
        name.text = i >= 0 ? Store.tabs.get(i).name : ""
        glyph = i >= 0 ? Store.tabs.get(i).glyph : "coffee"
        Qt.callLater(() => name.input.forceActiveFocus())
    }
    function save() {
        const title = name.text.trim()
        if (!title) return
        if (creating) {
            const id = Store.create(title, glyph)
            if (id > 0) Hypr.go(id)
        } else Store.update(Ui.editId, title, glyph)
        Ui.close()
    }
    Component.onCompleted: load()
    Connections {
        target: Ui
        function onEditIdChanged() { root.load() }
        function onModeChanged() { if (Ui.mode === "edit") root.load() }
    }

    Label { text: root.creating ? "New tab" : "Edit tab"; font.pixelSize: 16; font.weight: Font.Bold }
    Field {
        id: name
        width: parent.width
        hint: "Name"
        input.maximumLength: 16
        onAccepted: root.save()
    }

    Grid {
        columns: 6
        spacing: 6
        Repeater {
            model: ["home", "code", "sports_esports", "school", "coffee", "work",
                    "music_note", "movie", "brush", "chat", "mail", "public",
                    "terminal", "photo_camera", "shopping_cart", "book", "science", "folder"]
            Btn {
                id: choice
                required property string modelData
                width: 43; height: 40; radius: 12
                base: root.glyph === modelData ? Theme.latte : Theme.surface
                onClicked: root.glyph = choice.modelData
                Icon { anchors.centerIn: parent; glyph: choice.modelData }
            }
        }
    }

    ListRow {
        width: parent.width
        glyph: "check"
        title: root.creating ? "Create" : "Save"
        onClicked: root.save()
    }
    ListRow {
        width: parent.width
        visible: !root.creating && Store.count > 1
        readonly property bool occupied: Hypr.windows(Ui.editId) > 0
        glyph: "delete"
        title: "Delete tab"
        note: occupied ? "Close apps first" : ""
        onClicked: if (!occupied) {
            Store.remove(Ui.editId)
            Ui.close()
        }
    }
}
