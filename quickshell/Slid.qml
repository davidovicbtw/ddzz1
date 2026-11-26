import QtQuick
import "singletons"

// Flat slider: icon, thin accent line with a small square handle, percentage.
Item {
    id: s
    property real value: 0
    property string icon: ""
    signal moved(real v)
    signal iconClicked()
    implicitHeight: 28
    implicitWidth: 200
    readonly property real trackX: icon !== "" ? 30 : 0
    readonly property real trackW: width - trackX - 40

    Text {
        id: ic
        visible: s.icon !== ""
        width: 22; height: parent.height
        verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter
        text: s.icon
        font.family: Theme.icons; font.pixelSize: 13
        color: Theme.fg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: s.iconClicked() }
    }
    Rectangle {
        id: track
        x: s.trackX; width: s.trackW; height: 4
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.12)
        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, s.value)); height: parent.height; radius: height / 2
            color: Theme.accent
            Behavior on width { enabled: !ma.pressed; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            width: 10; height: 14; radius: height / 2
            x: parent.width * Math.max(0, Math.min(1, s.value)) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.fg
            border.width: 1; border.color: Theme.accent
            Behavior on x { enabled: !ma.pressed; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
    }
    Text {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: 34
        horizontalAlignment: Text.AlignRight
        text: Math.round(s.value * 100) + "%"
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
    }
    MouseArea {
        id: ma
        x: s.trackX - 6; width: s.trackW + 12; height: parent.height
        cursorShape: Qt.PointingHandCursor
        function upd(x) { s.moved(Math.max(0, Math.min(1, (x - 6) / s.trackW))); }
        onPressed: m => upd(m.x)
        onPositionChanged: m => { if (pressed) upd(m.x); }
        onWheel: w => s.moved(Math.max(0, Math.min(1, s.value + (w.angleDelta.y > 0 ? 0.04 : -0.04))))
    }
}
