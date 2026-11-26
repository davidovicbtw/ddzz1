import QtQuick
import "singletons"

// Flat quick-setting tile: 1px outline, accent when on. Optional switch on the right.
Rectangle {
    id: t
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    property bool hasSwitch: false
    signal clicked()
    signal rightClicked()
    signal switched()
    implicitHeight: 52
    radius: Theme.radius
    color: on ? Qt.rgba(Qt.color(Theme.accent).r, Qt.color(Theme.accent).g, Qt.color(Theme.accent).b, 0.14) : ma.containsMouse ? Theme.cardHover : Theme.card
    border.width: 1
    border.color: on ? Theme.accent : Theme.border
    Behavior on color { ColorAnimation { duration: Theme.dur } }
    Row {
        anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: t.hasSwitch ? 46 : 10; verticalCenter: parent.verticalCenter }
        spacing: 8
        Text { anchors.verticalCenter: parent.verticalCenter; width: 16; horizontalAlignment: Text.AlignHCenter; text: t.icon; font.family: Theme.icons; font.pixelSize: 15; color: t.on ? Theme.accent : Theme.dim }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24
            Text { width: parent.width; text: t.title; elide: Text.ElideRight; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.DemiBold; color: Theme.fg }
            Text { width: parent.width; visible: t.sub !== ""; text: t.sub; elide: Text.ElideRight; font.family: Theme.font; font.pixelSize: 10; color: Theme.dim }
        }
    }
    MouseArea {
        id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? t.rightClicked() : t.clicked()
    }
    Tog {
        visible: t.hasSwitch
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        implicitWidth: 30; implicitHeight: 18; width: 30; height: 18
        on: t.on
        onToggled: t.switched()
    }
}
