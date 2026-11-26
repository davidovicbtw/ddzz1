import QtQuick
import Quickshell
import Quickshell.Io
import "singletons"

// Running cat (Waycat font): runs faster with CPU load, falls asleep when idle.
Item {
    id: cat
    property real cpu: 0
    property int idle: 0
    property int frame: 0
    readonly property bool sleeping: idle >= 4
    property real prevA: 0
    property real prevT: 0
    implicitWidth: 28
    implicitHeight: parent ? parent.height : Theme.barH

    FontLoader { id: fl; source: Qt.resolvedUrl("Waycat.ttf") }

    Process {
        running: true
        command: ["sh", "-c", "while :; do head -1 /proc/stat; sleep 1; done"]
        stdout: SplitParser {
            onRead: line => {
                const f = line.trim().split(/\s+/).slice(1).map(Number);
                const active = f[0] + f[1] + f[2], total = active + f[3];
                if (cat.prevT > 0 && total > cat.prevT) cat.cpu = (active - cat.prevA) / (total - cat.prevT);
                cat.prevA = active; cat.prevT = total;
                cat.idle = cat.cpu < 0.02 ? cat.idle + 1 : 0;
            }
        }
    }
    Timer {
        running: true; repeat: true
        interval: cat.sleeping ? 260 : Math.max(50, 220 - cat.cpu * 100)
        onTriggered: cat.frame = (cat.frame + 1) % (cat.sleeping ? 8 : 5)
    }
    Text {
        anchors.centerIn: parent
        text: String.fromCharCode((cat.sleeping ? 71 : 65) + cat.frame)
        color: Theme.fg
        font.family: fl.name
        font.pixelSize: 20
    }
}
