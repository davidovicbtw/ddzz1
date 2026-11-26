import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import "singletons"

// ddzz bar: a floating rounded strip, plain text.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    mask: Region { x: 0; y: 0; width: win.width; height: win.hasPopup ? win.height : Theme.barH }
    WlrLayershell.keyboardFocus: win.hasPopup ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    color: "transparent"
    WlrLayershell.namespace: "ddzz1-bar"

    readonly property string sname: modelData.name
    readonly property bool hasPopup: Ui.popup !== "" && Ui.screenName === sname
    readonly property var player: Mpris.players.values.find(x => x.isPlaying) || Mpris.players.values[0] || null
    SystemClock { id: clock; precision: Config.seconds ? SystemClock.Seconds : SystemClock.Minutes }

    function pillFor(n) { return n === "clock" ? clockBtn : ctrlBtn; }
    Connections {
        target: Ui
        function onRequest(name) { if (win.modelData === Quickshell.screens[0]) win.pop(name, win.pillFor(name)); }
    }
    function pop(name, item) { const q = item.mapToItem(null, 0, 0); Ui.toggle(name, Qt.rect(q.x, 0, item.width, Theme.barH), sname); }
    function volText() { return (Audio.muted || Audio.volume <= 0.001 ? " " : " ") + Math.round(Audio.volume * 100) + "%"; }
    function batText() { return Sys.hasBattery ? (Sys.charging ? " " : "") + Math.round(Sys.percent) + "%" : ""; }

    Item {
        id: root
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.close()
        MouseArea { anchors.fill: parent; enabled: win.hasPopup; onPressed: Ui.close() }
        WifiPanel { screenName: win.sname }
        BtPanel { screenName: win.sname }
        VolPanel { screenName: win.sname }
        BatPanel { screenName: win.sname }
        Control { screenName: win.sname }
        ClockPanel { screenName: win.sname }
        MediaPanel { screenName: win.sname }
        NotifPanel { screenName: win.sname }

        Rectangle {
            id: strip
            x: Theme.m; y: Theme.m
            width: parent.width - 2 * Theme.m; height: Config.barHeight
            radius: Theme.radius
            color: Theme.bg
            border.width: 1; border.color: Theme.border

            // ---- left: workspaces, cat, window title ----
            Row {
                anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                spacing: 4
                height: parent.height
                Repeater {
                    model: Config.workspaces
                    delegate: Item {
                        id: wsd
                        required property int index
                        readonly property int wid: index + 1
                        readonly property var ws: Hyprland.workspaces.values.find(w => w.id === wid)
                        readonly property bool focused: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wid
                        width: 18; height: parent.height
                        Text {
                            anchors.centerIn: parent
                            text: wsd.wid
                            color: wsd.focused ? Theme.fg : wsd.ws ? Theme.dim : Qt.rgba(1, 1, 1, 0.22)
                            font.family: Theme.font; font.pixelSize: 12; font.bold: wsd.focused
                        }
                        Rectangle {
                            visible: wsd.focused
                            anchors { bottom: parent.bottom; bottomMargin: 2; horizontalCenter: parent.horizontalCenter }
                            width: 14; height: 2; color: Theme.accent
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + wsd.wid + "\" })")
                        }
                    }
                }
                Cat { height: parent.height }
                Text {
                    readonly property string t: Hyprland.activeToplevel ? Hyprland.activeToplevel.title : ""
                    anchors.verticalCenter: parent.verticalCenter
                    leftPadding: 8
                    width: Math.min(implicitWidth, 320)
                    text: t
                    elide: Text.ElideRight
                    color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                }
            }

            // ---- right: plain text status ----
            Row {
                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                spacing: 4
                height: parent.height
                Item {
                    visible: Sys.recording
                    width: visible ? recLbl.implicitWidth + 14 : 0; height: parent.height
                    Text {
                        id: recLbl
                        anchors.centerIn: parent
                        text: recMa.containsMouse ? "■ stop" : "● REC " + Sys.recTime
                        color: Theme.danger; font.family: Theme.font; font.pixelSize: 12
                    }
                    MouseArea { id: recMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Sys.stopRec() }
                }
                Repeater {
                    model: SystemTray.items.values.filter(i => !/nm-applet|network ?manager/i.test((i.id || "") + " " + (i.title || "")))
                    delegate: Item {
                        id: ti
                        required property var modelData
                        width: 22; height: parent.height
                        Image { anchors.centerIn: parent; width: 14; height: 14; source: ti.modelData.icon; sourceSize: Qt.size(32, 32) }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: m => {
                                if (m.button === Qt.RightButton && ti.modelData.hasMenu) ti.modelData.display(win, ti.mapToItem(null, 0, 0).x, Theme.barH);
                                else ti.modelData.activate();
                            }
                        }
                    }
                }
                Item {
                    id: musicBtn
                    readonly property bool has: win.player && win.player.trackTitle !== ""
                    width: musicRow.implicitWidth + 16; height: parent.height
                    Rectangle {
                        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
                        radius: Theme.radius
                        color: musicMa.containsMouse ? Theme.cardHover : "transparent"
                    }
                    Row {
                        id: musicRow
                        anchors.centerIn: parent
                        spacing: 7
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: musicBtn.has && win.player.isPlaying ? "\uf001" : "\uf001"
                            color: musicBtn.has && win.player.isPlaying ? Theme.accent : Theme.dim
                            font.family: Theme.icons; font.pixelSize: 12
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, 230)
                            text: musicBtn.has ? (win.player.trackArtist ? win.player.trackArtist + " - " : "") + win.player.trackTitle : "Nothing playing"
                            elide: Text.ElideRight
                            color: musicBtn.has ? Theme.fg : Theme.dim
                            font.family: Theme.font; font.pixelSize: 12
                        }
                    }
                    MouseArea {
                        id: musicMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: m => { if (m.button === Qt.RightButton) { if (win.player) win.player.togglePlaying(); } else win.pop("ctrl", musicBtn); }
                        onWheel: w => { if (win.player) w.angleDelta.y > 0 ? win.player.previous() : win.player.next(); }
                    }
                }
                Item {
                    id: ctrlBtn
                    width: ctrlRow.implicitWidth + 16; height: parent.height
                    readonly property bool open: Ui.popup === "ctrl" && Ui.screenName === win.sname
                    Rectangle {
                        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
                        radius: Theme.radius
                        color: ctrlBtn.open ? Qt.rgba(1, 1, 1, 0.16) : ctrlMa.containsMouse ? Theme.cardHover : "transparent"
                    }
                    Row {
                        id: ctrlRow
                        anchors.centerIn: parent
                        spacing: 9
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Net.wired && !Net.ssid ? "\uf6ff" : "\uf1eb"; color: Net.connected ? Theme.fg : Theme.dim; font.family: Theme.icons; font.pixelSize: 12 }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Audio.muted || Audio.volume <= 0.001 ? "\uf026" : "\uf028"; color: Theme.fg; font.family: Theme.icons; font.pixelSize: 12 }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: win.batText(); color: Sys.hasBattery && !Sys.charging && Sys.percent < 15 ? Theme.danger : Theme.fg; font.family: Theme.font; font.pixelSize: 12 }
                        Rectangle { visible: Notifs.unread > 0 || (win.player && win.player.isPlaying); anchors.verticalCenter: parent.verticalCenter; width: 5; height: 5; radius: Theme.radius; color: Theme.accent }
                    }
                    MouseArea {
                        id: ctrlMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: m => { if (m.button === Qt.RightButton) Audio.toggleMute(); else win.pop("ctrl", ctrlBtn); }
                        onWheel: w => Audio.setVolume(Audio.volume + (w.angleDelta.y > 0 ? 0.04 : -0.04))
                    }
                }
                Item {
                    id: clockBtn
                    width: clockTxt.implicitWidth + 16; height: parent.height
                    Rectangle {
                        anchors { fill: parent; topMargin: 4; bottomMargin: 4 }
                        radius: Theme.radius
                        color: Ui.popup === "clock" && Ui.screenName === win.sname ? Qt.rgba(1, 1, 1, 0.16) : clockMa.containsMouse ? Theme.cardHover : "transparent"
                    }
                    Text {
                        id: clockTxt
                        anchors.centerIn: parent
                        text: Qt.formatDateTime(clock.date, "dd-MM-yyyy ") + Qt.formatDateTime(clock.date, Config.seconds ? (Config.clock24 ? "HH:mm:ss" : "h:mm:ss AP") : (Config.clock24 ? "HH:mm" : "h:mm AP"))
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 12
                    }
                    MouseArea { id: clockMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.pop("clock", clockBtn) }
                }
            }
        }
    }
}
