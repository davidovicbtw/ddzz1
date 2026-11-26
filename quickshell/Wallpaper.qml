import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "singletons"

// ddzz1 wallpaper picker: instant thumbnail grid (cached 640px thumbs). Type to filter (names or colours: red, blue, kırmızı, mavi ...), up/down to browse, Enter to apply.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "ddzz1-wallpaper"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.wallpaper ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    property var all: []
    property string query: ""
    readonly property var files: filter(all, query)
    readonly property var alias: ({ "kırmızı": "red", "kirmizi": "red", "turuncu": "orange", "sarı": "yellow", "sari": "yellow", "yeşil": "green", "yesil": "green", "turkuaz": "cyan", "mavi": "blue", "mor": "purple", "pembe": "pink", "kahverengi": "brown", "kahve": "brown", "siyah": "black", "gri": "gray", "beyaz": "white", "koyu": "dark", "açık": "light", "acik": "light" })
    property string applied: ""
    property bool linger: false
    property bool shown: false
    visible: Ui.wallpaper || linger
    readonly property string selPath: grid.currentIndex >= 0 && grid.currentIndex < files.length ? files[grid.currentIndex] : ""

    function nameOf(p) { return p ? p.split("/").pop() : ""; }
    function filter(l, q) {
        const words = q.toLowerCase().split(/\s+/).filter(w => w !== "").map(w => alias[w] || w);
        if (words.length === 0) return l.map(e => e.path);
        return l.filter(e => {
            const name = nameOf(e.path).toLowerCase();
            return words.every(w => name.indexOf(w) >= 0 || e.tags.some(t => t.indexOf(w) === 0));
        }).map(e => e.path);
    }
    function apply(p) {
        if (!p) return;
        applied = p;
        Quickshell.execDetached(["sh", "-c",
            'awww img "$1" --transition-type fade --transition-duration 0.25 --transition-fps 60 && mkdir -p ~/.config/ddzz1 && printf %s "$1" > ~/.config/ddzz1/wallpaper && ddzz1-colors "$1"',
            "sh", p]);
    }
    property var thumbs: ({})
    function focusApplied() {
        const i = files.indexOf(applied);
        grid.currentIndex = i >= 0 ? i : 0;
        grid.positionViewAtIndex(grid.currentIndex, GridView.Center);
    }

    Process {
        id: lister
        command: [Quickshell.env("HOME") + "/.local/bin/ddzz1-walls", win.dir]
        stdout: StdioCollector {
            onStreamFinished: {
                const th = {};
                const rows = text.split("\n").filter(l => l !== "").map(l => {
                    const c = l.split("\t");
                    th[c[0]] = c[1];
                    return { path: c[0], tags: (c[2] || "").split(" ").filter(t => t !== "") };
                });
                const fresh = win.all.length === 0 || rows.length !== win.all.length;
                win.thumbs = th;
                if (fresh) win.all = rows;
                win.focusApplied();
            }
        }
    }
    Process {
        id: querier
        command: ["sh", "-c", "awww query | sed -n 's/.*image: //p' | head -1"]
        stdout: StdioCollector { onStreamFinished: { win.applied = text.trim(); win.focusApplied(); } }
    }
    Component.onCompleted: { lister.running = true; querier.running = true; }
    onFilesChanged: if (visible) grid.currentIndex = 0

    Connections {
        target: Ui
        function onWallpaperChanged() {
            if (Ui.wallpaper) {
                win.linger = true;
                search.text = Ui.wallQuery; win.query = Ui.wallQuery;
                win.shown = true;
                search.forceActiveFocus();
                win.focusApplied();
                lister.running = false; lister.running = true;
                querier.running = false; querier.running = true;
            } else { win.shown = false; hide.restart(); }
        }
    }
    Timer { id: hide; interval: 80; onTriggered: win.linger = false }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.5)
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 80 } }
        MouseArea { anchors.fill: parent; onClicked: Ui.wallpaper = false }
    }

    Rectangle {
        id: box
        width: Math.min(1180, parent.width - 120)
        height: Math.min(760, parent.height - 120)
        anchors.centerIn: parent
        radius: Theme.radius + 4
        color: Theme.panel
        border.width: 1; border.color: Theme.accent
        opacity: win.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 80 } }
        MouseArea { anchors.fill: parent }

        // search + count
        Rectangle {
            id: bar
            x: 12; y: 12; width: parent.width - 24; height: 38
            radius: Theme.radius
            color: Qt.rgba(0, 0, 0, 0.3)
            border.width: 1; border.color: Theme.border
            Text { x: 14; height: parent.height; verticalAlignment: Text.AlignVCenter; text: ">"; color: Theme.accent; font.family: Theme.font; font.pixelSize: 14; font.bold: true }
            TextInput {
                id: search
                x: 34; width: parent.width - 120; height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 14
                selectionColor: Theme.accent; selectedTextColor: Theme.accentText
                clip: true
                onTextChanged: win.query = text
                Keys.onEscapePressed: Ui.wallpaper = false
                Keys.onLeftPressed: grid.moveCurrentIndexLeft()
                Keys.onRightPressed: grid.moveCurrentIndexRight()
                Keys.onDownPressed: grid.moveCurrentIndexDown()
                Keys.onUpPressed: grid.moveCurrentIndexUp()
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_PageDown) { grid.currentIndex = Math.min(grid.count - 1, grid.currentIndex + grid.cols * 3); e.accepted = true; }
                    else if (e.key === Qt.Key_PageUp) { grid.currentIndex = Math.max(0, grid.currentIndex - grid.cols * 3); e.accepted = true; }
                }
                Keys.onReturnPressed: { win.apply(win.selPath); Ui.wallpaper = false; }
                Text { visible: search.text === ""; anchors.verticalCenter: parent.verticalCenter; text: "filter  (name, red, mavi…)"; color: Qt.rgba(1, 1, 1, 0.28); font: search.font }
            }
            Text {
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                text: (win.files.length ? grid.currentIndex + 1 : 0) + "/" + win.files.length
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
            }
        }

        GridView {
            id: grid
            readonly property int cols: Math.max(2, Math.floor(width / 280))
            anchors { left: parent.left; right: parent.right; top: bar.bottom; topMargin: 8; bottom: foot.top; leftMargin: 6; rightMargin: 6 }
            cellWidth: Math.floor(width / cols)
            cellHeight: Math.round(cellWidth * 0.5625)
            clip: true
            model: win.files
            currentIndex: 0
            cacheBuffer: 2000
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item {
                id: cell
                required property string modelData
                required property int index
                width: grid.cellWidth; height: grid.cellHeight
                readonly property bool cur: GridView.isCurrentItem
                Rectangle {
                    id: card
                    anchors { fill: parent; margins: 5 }
                    radius: Theme.radius
                    color: Qt.rgba(1, 1, 1, 0.05)
                    border.width: cell.cur ? 2 : 0; border.color: Theme.accent
                    Rectangle { id: m; anchors { fill: parent; margins: 2 } radius: Theme.radius - 2; visible: false; layer.enabled: true }
                    Image {
                        anchors { fill: parent; margins: 2 }
                        source: "file://" + (win.thumbs[cell.modelData] || cell.modelData)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: false
                        cache: true
                        sourceSize: Qt.size(480, 270)
                        layer.enabled: true
                        layer.effect: MultiEffect { maskEnabled: true; maskSource: m }
                    }
                    Rectangle {
                        visible: cell.cur
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
                        height: 22; radius: Theme.radius - 2
                        color: Qt.rgba(0, 0, 0, 0.6)
                        Text { anchors { fill: parent; leftMargin: 8; rightMargin: 8 } verticalAlignment: Text.AlignVCenter; text: win.nameOf(cell.modelData); elide: Text.ElideMiddle; color: Theme.fg; font.family: Theme.font; font.pixelSize: 11 }
                    }
                    Rectangle {
                        visible: cell.modelData === win.applied
                        anchors { right: parent.right; top: parent.top; margins: 8 }
                        width: 10; height: 10; radius: 5; color: Theme.accent
                    }
                    MouseArea { anchors.fill: parent; onClicked: { grid.currentIndex = cell.index; win.apply(cell.modelData); Ui.wallpaper = false; } }
                }
            }
            Text { visible: win.files.length === 0; anchors.centerIn: parent; text: "no wallpapers match"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        }

        Item {
            id: foot
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 28
            Text {
                x: 18; height: parent.height; verticalAlignment: Text.AlignVCenter
                text: "arrows browse    enter / click apply    esc close    type to filter"
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
            }
        }
    }
}
