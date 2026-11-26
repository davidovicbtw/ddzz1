pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User settings live in ~/.config/ddzz1/settings.json (edited by the `ddzz1` CLI).
Singleton {
    id: root
    readonly property alias data: adapter
    property string accent: adapter.accent
    property real opacity: adapter.opacity
    property int workspaces: adapter.workspaces
    property bool clock24: adapter.clock24
    property bool seconds: adapter.seconds
    property int barHeight: adapter.barHeight
    property int gap: adapter.gap
    property int radius: adapter.radius
    property bool notifications: adapter.notifications
    property bool animations: adapter.animations
    property string terminal: adapter.terminal
    property string search: adapter.search
    property int lockAfter: adapter.lockAfter
    property int screenOffAfter: adapter.screenOffAfter

    FileView {
        path: Quickshell.env("HOME") + "/.config/ddzz1/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: adapter
            property string accent: "#8fd3d6"
            property real opacity: 1.0
            property int workspaces: 5
            property bool clock24: true
            property bool seconds: false
            property int barHeight: 28
            property int gap: 6
            property int radius: 9
            property bool notifications: true
            property bool animations: true
            property string terminal: "kitty"
            property string search: "https://www.google.com/search?q="
            property int lockAfter: 300
            property int screenOffAfter: 330
        }
    }
}
