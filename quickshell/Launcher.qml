import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import "singletons"

// ddzz launcher: one input, a short list. Apps by default; ">" runs a shell command,
// "v " opens clipboard history, "w " opens wallpapers, "? " / "g " searches the web.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "ddzz1-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.launcher ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    visible: Ui.launcher

    readonly property string home: Quickshell.env("HOME")
    readonly property var actions: [
        { title: "Lock", kw: "lock screen", icon: "", cmd: home + "/.local/bin/ddzz1-lock" },
        { title: "Power menu", kw: "power shutdown reboot logout", icon: "", ui: "power" },
        { title: "Wallpaper", kw: "wallpaper background change", icon: "", ui: "wall" },
        { title: "Clipboard", kw: "clipboard history", icon: "", ui: "clip" }
    ]

    function score(name, q) {
        const n = name.toLowerCase();
        if (n === q) return 100;
        if (n.startsWith(q)) return 80;
        if (n.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 60;
        if (n.includes(q)) return 40;
        return 0;
    }
    readonly property var items: {
        const t = input.text, q = t.trim().toLowerCase();
        if (t.startsWith(">")) return [{ title: "run  " + t.slice(1).trim(), icon: "", cmd: t.slice(1).trim(), isCmd: true }];
        if (/^(\?|g) /.test(t)) { const s = t.replace(/^(\?|g) /, ""); return [{ title: "search  " + s, icon: "", url: Config.search + encodeURIComponent(s) }]; }
        if (q === "") return [];
        const out = [];
        for (const e of DesktopEntries.applications.values) {
            const s = Math.max(win.score(e.name, q), win.score(e.genericName || "", q) * 0.7, (e.keywords || []).some(k => k.toLowerCase().startsWith(q)) ? 30 : 0);
            if (s > 0) out.push({ title: e.name, icon: "", iconSrc: Quickshell.iconPath(e.icon, "application-x-executable"), entry: e, s: s });
        }
        for (const a of win.actions) { const s = Math.max(win.score(a.title, q), a.kw.includes(q) ? 35 : 0); if (s > 0) out.push({ title: a.title, icon: a.icon, cmd: a.cmd, ui: a.ui, s: s }); }
        out.sort((a, b) => b.s - a.s || a.title.localeCompare(b.title));
        return out.slice(0, 8);
    }

    function pick(it) {
        if (!it) return;
        Ui.closeAll();
        if (it.entry) it.entry.execute();
        else if (it.url) Sys.run("xdg-open '" + it.url.replace(/'/g, "%27") + "'");
        else if (it.ui === "power") Ui.togglePower();
        else if (it.ui === "wall") Ui.toggleWallpaper();
        else if (it.ui === "clip") Ui.toggleClipboard();
        else if (it.cmd) Sys.run(it.cmd);
    }

    Connections {
        target: Ui
        function onLauncherChanged() {
            if (Ui.launcher) { input.text = Ui.query; list.currentIndex = 0; Qt.callLater(() => input.forceActiveFocus()); }
        }
    }

    MouseArea { anchors.fill: parent; onPressed: Ui.closeAll() }

    Rectangle {
        id: box
        width: 520
        height: 46 + (win.items.length > 0 ? win.items.length * 36 + 12 : 0)
        x: (parent.width - width) / 2
        y: parent.height * 0.22
        radius: Theme.radius
        color: Theme.panel
        border.width: 1
        border.color: Theme.accent
        clip: true
        Behavior on height { NumberAnimation { duration: Theme.dur; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }

        Row {
            x: 14; width: parent.width - 28; height: 46
            spacing: 10
            Text { anchors.verticalCenter: parent.verticalCenter; text: ""; color: Theme.accent; font.family: Theme.icons; font.pixelSize: 14 }
            TextInput {
                id: input
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 30
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 14
                selectionColor: Theme.accent; selectedTextColor: Theme.accentText
                clip: true
                onTextChanged: {
                    list.currentIndex = 0;
                    if (text === "v ") { Ui.closeAll(); Ui.toggleClipboard(); }
                    else if (text === "w ") { Ui.closeAll(); Ui.toggleWallpaper(); }
                }
                Keys.onEscapePressed: Ui.closeAll()
                Keys.onDownPressed: list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1)
                Keys.onUpPressed: list.currentIndex = Math.max(0, list.currentIndex - 1)
                Keys.onTabPressed: list.currentIndex = (list.currentIndex + 1) % Math.max(1, list.count)
                Keys.onReturnPressed: win.pick(win.items[list.currentIndex])
                Text {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: "type to search…"
                    color: Qt.rgba(1, 1, 1, 0.3); font: input.font
                }
            }
        }
        ListView {
            id: list
            anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 46; margins: 6 }
            height: win.items.length * 36
            interactive: false
            model: win.items
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: list.width; height: 36
                radius: Theme.radius
                color: ListView.isCurrentItem ? Qt.rgba(1, 1, 1, 0.09) : "transparent"
                Rectangle { visible: row.ListView.isCurrentItem; width: 2; height: 18; anchors.verticalCenter: parent.verticalCenter; color: Theme.accent }
                Row {
                    x: 12; height: parent.height; spacing: 10
                    Item {
                        width: 20; height: parent.height
                        IconImage { visible: !!row.modelData.iconSrc; anchors.centerIn: parent; implicitSize: 18; source: row.modelData.iconSrc || "" }
                        Text { visible: !row.modelData.iconSrc; anchors.centerIn: parent; text: row.modelData.icon; color: Theme.dim; font.family: Theme.icons; font.pixelSize: 13 }
                    }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: row.modelData.title; color: Theme.fg; font.family: Theme.font; font.pixelSize: 13 }
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: list.currentIndex = row.index; onClicked: win.pick(row.modelData) }
            }
        }
    }
}
