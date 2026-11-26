import QtQuick
import Quickshell
import Quickshell.Wayland
import "singletons"

// ddzz power menu: a short flat list. Arrows + Enter, number keys, or click. Esc closes.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "ddzz1-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.powermenu ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool linger: false
    property bool shown: false
    property int sel: 0
    visible: Ui.powermenu || linger

    readonly property var items: [
        { title: "lock", icon: "", cmd: "$HOME/.local/bin/ddzz1-lock" },
        { title: "sleep", icon: "", cmd: "systemctl suspend" },
        { title: "log out", icon: "", cmd: "hyprctl dispatch 'hl.dsp.exit()' || hyprctl dispatch exit" },
        { title: "restart", icon: "", cmd: "systemctl reboot" },
        { title: "shut down", icon: "", cmd: "systemctl poweroff", danger: true }
    ]

    Connections {
        target: Ui
        function onPowermenuChanged() {
            if (Ui.powermenu) { win.linger = true; win.sel = 0; Qt.callLater(() => { win.shown = true; keys.forceActiveFocus(); }); }
            else { win.shown = false; hide.restart(); }
        }
    }
    Timer { id: hide; interval: 160; onTriggered: win.linger = false }
    function activate(i) { const it = items[i]; Ui.powermenu = false; Sys.run(it.cmd); }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.55)
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        MouseArea { anchors.fill: parent; onClicked: Ui.powermenu = false }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.powermenu = false
        Keys.onUpPressed: win.sel = (win.sel + win.items.length - 1) % win.items.length
        Keys.onDownPressed: win.sel = (win.sel + 1) % win.items.length
        Keys.onReturnPressed: win.activate(win.sel)
        Keys.onPressed: e => {
            const n = e.key - Qt.Key_1;
            if (n >= 0 && n < win.items.length) { win.activate(n); e.accepted = true; }
        }
    }

    Rectangle {
        width: 300
        height: 30 + win.items.length * 38 + 18
        anchors.centerIn: parent
        radius: Theme.radius + 4
        color: Theme.panel
        border.width: 1; border.color: Theme.accent
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        MouseArea { anchors.fill: parent }
        Item {
            width: parent.width; height: 30
            Text { x: 14; height: parent.height; verticalAlignment: Text.AlignVCenter; text: "power"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }
        }
        Column {
            y: 36; x: 8; width: parent.width - 16
            Repeater {
                model: win.items
                delegate: Rectangle {
                    id: r
                    required property var modelData
                    required property int index
                    width: parent.width; height: 38
                    radius: Theme.radius
                    color: win.sel === index ? Qt.rgba(1, 1, 1, 0.09) : "transparent"
                    Rectangle { visible: win.sel === r.index; x: 4; anchors.verticalCenter: parent.verticalCenter; width: 3; height: 16; radius: 2; color: modelData.danger ? Theme.danger : Theme.accent }
                    Row {
                        x: 18; height: parent.height; spacing: 12
                        Text { anchors.verticalCenter: parent.verticalCenter; width: 18; horizontalAlignment: Text.AlignHCenter; text: modelData.icon; font.family: Theme.icons; font.pixelSize: 14; color: modelData.danger ? Theme.danger : Theme.fg }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.title; font.family: Theme.font; font.pixelSize: 13; color: modelData.danger ? Theme.danger : Theme.fg }
                    }
                    Text { anchors.right: parent.right; anchors.rightMargin: 16; height: parent.height; verticalAlignment: Text.AlignVCenter; text: r.index + 1; color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: win.sel = r.index; onClicked: win.activate(r.index) }
                }
            }
        }
    }
}
