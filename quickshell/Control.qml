import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import "singletons"

// The one menu. Pages: main (media, toggles, sliders, shortcuts), wifi (real network list), bt (devices).
Panel {
    id: p
    name: "ctrl"
    panelWidth: 348
    property string view: "main"
    property string expanded: ""
    readonly property var player: Mpris.players.values.find(x => x.isPlaying) || Mpris.players.values[0] || null
    readonly property bool hasTrack: player && player.trackTitle !== ""
    readonly property var ad: Bluetooth.defaultAdapter
    readonly property var profNames: ({ "power-saver": "Saver", "balanced": "Balanced", "performance": "Performance" })

    onOpened: { view = "main"; expanded = ""; }
    function nextProfile() {
        const i = Sys.profiles.indexOf(Sys.profile);
        Sys.setProfile(Sys.profiles[(i + 1) % Sys.profiles.length]);
    }
    function go(fn) { Ui.closeAll(); fn(); }
    function btGlyph(ic) {
        if (!ic) return "";
        if (ic.indexOf("headset") >= 0 || ic.indexOf("headphone") >= 0) return "";
        if (ic.indexOf("keyboard") >= 0) return "";
        if (ic.indexOf("mouse") >= 0) return "";
        if (ic.indexOf("phone") >= 0) return "";
        return "";
    }
    function openWifi() { view = "wifi"; expanded = ""; Net.refresh(); Net.scan(); }
    function openBt() { view = "bt"; if (ad && ad.enabled) ad.discovering = true; }
    onViewChanged: if (view !== "bt" && ad) ad.discovering = false

    // ================= main =================
    ColumnLayout {
        Layout.fillWidth: true
        visible: p.view === "main"
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 68
            radius: Theme.radius
            color: Theme.card
            border.width: 1; border.color: Theme.border
            RowLayout {
                anchors { fill: parent; margins: 9 }
                spacing: 11
                Rectangle {
                    Layout.preferredWidth: 50; Layout.preferredHeight: 50
                    radius: Theme.radius; color: Qt.rgba(1, 1, 1, 0.06); clip: true
                    Image {
                        anchors.fill: parent
                        source: p.hasTrack ? p.player.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    Text { anchors.centerIn: parent; text: ""; font.family: Theme.icons; font.pixelSize: 18; color: Theme.dim }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: p.hasTrack ? p.player.trackTitle : "Nothing playing"
                        elide: Text.ElideRight
                        color: p.hasTrack ? Theme.fg : Theme.dim
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: p.hasTrack
                        text: p.hasTrack ? (p.player.trackArtist || p.player.identity) : ""
                        elide: Text.ElideRight
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 10
                    }
                }
                Row {
                    visible: p.hasTrack
                    spacing: 0
                    IconBtn { icon: ""; size: 11; onClicked: p.player.previous() }
                    IconBtn { icon: p.player && p.player.isPlaying ? "" : ""; size: 12; color: Theme.accent; onClicked: p.player.togglePlaying() }
                    IconBtn { icon: ""; size: 11; onClicked: p.player.next() }
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 8; columnSpacing: 8
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""; title: "Wi-Fi"; hasSwitch: true
                sub: Net.enabled ? (Net.ssid || (Net.wired ? "Wired" : "Not connected")) : "Off"
                on: Net.enabled
                onClicked: p.openWifi()
                onSwitched: Net.toggle()
            }
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""; title: "Bluetooth"; hasSwitch: true
                sub: p.ad ? (p.ad.enabled ? "On" : "Off") : "No adapter"
                on: p.ad ? p.ad.enabled : false
                onClicked: p.openBt()
                onSwitched: if (p.ad) p.ad.enabled = !p.ad.enabled
            }
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: Notifs.dnd ? "" : ""; title: "Focus"
                sub: Notifs.dnd ? "Do not disturb" : (Notifs.unread > 0 ? Notifs.unread + " new" : "Notifications on")
                on: Notifs.dnd
                onClicked: Notifs.dnd = !Notifs.dnd
                onRightClicked: Ui.request("notif")
            }
            Tile {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                icon: ""; title: p.profNames[Sys.profile] || "Power"
                sub: Sys.hasBattery ? Math.round(Sys.percent) + "%" + (Sys.eta() ? " · " + Sys.eta() : "") : "Power profile"
                on: Sys.profile === "performance"
                onClicked: p.nextProfile()
            }
            Tile {
                Layout.fillWidth: true; Layout.columnSpan: 2
                icon: ""; title: "Ultra performance"
                sub: Sys.ultra ? "On · turbo + fan max" : "Off · overclock + fan max"
                on: Sys.ultra
                onClicked: Sys.toggleUltra()
            }
        }

        Slid {
            Layout.fillWidth: true
            icon: Audio.muted || Audio.volume <= 0.001 ? "" : Audio.volume < 0.4 ? "" : ""
            value: Audio.muted ? 0 : Audio.volume
            onMoved: v => Audio.setVolume(v)
            onIconClicked: Audio.toggleMute()
        }
        Slid {
            visible: Brightness.available
            Layout.fillWidth: true
            icon: ""
            value: Brightness.value
            onMoved: v => Brightness.set(v)
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: [
                    { i: "", a: "wall" }, { i: "", a: "shot" }, { i: "", a: "notif" },
                    { i: "", a: "lock" }, { i: "", a: "power" }
                ]
                delegate: Rectangle {
                    id: sb
                    required property var modelData
                    Layout.fillWidth: true; Layout.preferredWidth: 1
                    implicitHeight: 34
                    radius: Theme.radius
                    color: sma.containsMouse ? Theme.cardHover : Theme.card
                    border.width: 1; border.color: Theme.border
                    Behavior on color { ColorAnimation { duration: Theme.dur } }
                    Text { anchors.centerIn: parent; text: sb.modelData.i; font.family: Theme.icons; font.pixelSize: 13; color: sb.modelData.a === "power" ? Theme.danger : Theme.fg }
                    Rectangle {
                        visible: sb.modelData.a === "notif" && Notifs.unread > 0
                        width: 5; height: 5; radius: Theme.radius; color: Theme.accent
                        anchors { top: parent.top; right: parent.right; margins: 6 }
                    }
                    MouseArea {
                        id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const a = sb.modelData.a;
                            if (a === "notif") Ui.request("notif");
                            else if (a === "wall") p.go(() => Ui.toggleWallpaper());
                            else if (a === "power") p.go(() => Ui.togglePower());
                            else if (a === "lock") p.go(() => Sys.lock());
                            else if (a === "shot") p.go(() => Sys.run("sleep 0.4; $HOME/.local/bin/ddzz1-shot"));
                        }
                    }
                }
            }
        }
    }

    // ================= wifi =================
    ColumnLayout {
        Layout.fillWidth: true
        visible: p.view === "wifi"
        spacing: 8
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "  Wi-Fi"
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold
                Layout.fillWidth: true
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.view = "main" }
            }
            Tog { on: Net.enabled; onToggled: Net.toggle() }
        }
        Text {
            visible: Net.error !== ""
            Layout.fillWidth: true
            text: Net.error; wrapMode: Text.WordWrap
            color: Theme.danger; font.family: Theme.font; font.pixelSize: 11
        }
        Text { visible: !Net.enabled; text: "Wi-Fi is turned off"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        ListView {
            id: wl
            visible: Net.enabled
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, 270)
            clip: true; spacing: 2
            model: Net.networks
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item {
                id: d
                required property var modelData
                readonly property bool open: p.expanded === modelData.ssid
                width: wl.width
                height: open ? 92 : 44
                Behavior on height { NumberAnimation { duration: Theme.dur; easing.type: Easing.OutCubic } }
                clip: true
                Row2 {
                    width: parent.width; height: 44
                    icon: modelData.signal > 66 ? "" : modelData.signal > 33 ? "" : ""
                    iconColor: modelData.active ? Theme.accent : Qt.rgba(1, 1, 1, 0.3 + modelData.signal / 150)
                    title: modelData.ssid
                    subtitle: modelData.active ? (Net.busy ? "Connecting…" : "Connected · click to disconnect") : Net.isKnown(modelData.ssid) ? "Saved" : modelData.secure ? "Secured" : "Open"
                    trailing: modelData.active ? "" : modelData.secure ? "" : ""
                    highlighted: modelData.active
                    onClicked: {
                        if (modelData.active) { Net.disconnect(); return; }
                        if (modelData.secure && !Net.isKnown(modelData.ssid)) {
                            p.expanded = d.open ? "" : modelData.ssid;
                            if (!d.open) pw.forceActiveFocus();
                        } else Net.connectTo(modelData.ssid, "");
                    }
                }
                RowLayout {
                    y: 48; x: 4; width: parent.width - 8; spacing: 8
                    Field {
                        id: pw
                        Layout.fillWidth: true
                        password: true; placeholder: "Password"
                        onAccepted: { Net.connectTo(modelData.ssid, text); text = ""; p.expanded = ""; }
                    }
                    Btn { text: "Join"; filled: true; onClicked: { Net.connectTo(modelData.ssid, pw.text); pw.text = ""; p.expanded = ""; } }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Btn { text: "Scan"; icon: ""; onClicked: Net.scan() }
            Item { Layout.fillWidth: true }
            Btn { text: "Settings"; icon: ""; onClicked: { Ui.closeAll(); Sys.run(Config.terminal + " -e nmtui"); } }
        }
    }

    // ================= bluetooth =================
    ColumnLayout {
        Layout.fillWidth: true
        visible: p.view === "bt"
        spacing: 8
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "  Bluetooth"
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold
                Layout.fillWidth: true
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.view = "main" }
            }
            Tog {
                on: p.ad ? p.ad.enabled : false
                onToggled: if (p.ad) { p.ad.enabled = !p.ad.enabled; p.ad.discovering = p.ad.enabled; }
            }
        }
        Text { visible: !p.ad; text: "No Bluetooth adapter found"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        Text { visible: p.ad && !p.ad.enabled; text: "Bluetooth is turned off"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        ListView {
            id: bl
            visible: p.ad && p.ad.enabled
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, 270)
            clip: true; spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: p.ad ? p.ad.devices : null
            delegate: Row2 {
                required property var modelData
                width: bl.width
                visible: modelData.paired || (modelData.name && modelData.name !== modelData.address.replace(/:/g, "-"))
                height: visible ? 44 : 0
                icon: p.btGlyph(modelData.icon)
                iconColor: modelData.connected ? Theme.accent : Theme.fg
                title: modelData.name || modelData.address
                subtitle: modelData.pairing ? "Pairing…" : modelData.connected ? "Connected" : modelData.paired ? "Paired" : "Available"
                trailing: modelData.batteryAvailable ? Math.round(modelData.battery * (modelData.battery <= 1 ? 100 : 1)) + "%" : ""
                highlighted: modelData.connected
                onClicked: {
                    if (modelData.connected) modelData.disconnect();
                    else if (modelData.paired) modelData.connect();
                    else modelData.pair();
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Btn {
                text: p.ad && p.ad.discovering ? "Scanning…" : "Scan"; icon: ""
                filled: p.ad && p.ad.discovering
                onClicked: if (p.ad) p.ad.discovering = !p.ad.discovering
            }
            Item { Layout.fillWidth: true }
            Btn { text: "Settings"; icon: ""; onClicked: { Ui.closeAll(); Sys.run(Config.terminal + " -e bluetoothctl"); } }
        }
    }
}
