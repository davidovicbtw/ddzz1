import QtQuick
import QtQuick.Effects

// ddzz1 lock screen: huge clock, a cat running in place on a track, password shown as paw prints.
Item {
    id: root
    property string wallpaper: ""
    property string font: "JetBrainsMono Nerd Font Mono"
    property string iconFont: "JetBrainsMono Nerd Font"
    property string user: ""
    property string face: ""
    property string message: ""
    property bool busy: false
    property bool failed: false
    property bool demo: false
    property bool shown: false
    property bool leaving: false
    readonly property color accent: "#8fd3d6"
    readonly property color danger: "#ff6b8a"
    signal submit(string password)
    signal dismissed()
    signal gone()

    property string password: ""
    property date now: new Date()
    focus: true

    Component.onCompleted: { forceActiveFocus(); shown = true; }
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

    function fail() { root.password = ""; root.failed = true; shake.restart(); failTimer.restart(); }
    function leave() { if (leaving) return; leaving = true; shown = false; leaveTimer.restart(); }
    Timer { id: leaveTimer; interval: 700; onTriggered: root.gone() }
    Timer { id: failTimer; interval: 1800; onTriggered: root.failed = false }
    property real appear: shown ? 1 : 0
    Behavior on appear { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

    Keys.onPressed: event => {
        if (root.busy || root.leaving) return;
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.submit(root.password);
        else if (event.key === Qt.Key_Backspace) root.password = root.password.slice(0, -1);
        else if (event.key === Qt.Key_Escape) { if (root.password.length) root.password = ""; else if (root.demo) root.dismissed(); }
        else if (event.text.length > 0 && event.text.charCodeAt(0) >= 32 && !(event.modifiers & Qt.ControlModifier)) root.password += event.text;
        event.accepted = true;
    }

    // ---- backdrop ----
    Rectangle { anchors.fill: parent; color: "#0b0c10" }
    Item {
        anchors.fill: parent
        opacity: root.appear
        layer.enabled: true
        Image {
            id: bg
            anchors.fill: parent
            source: root.wallpaper !== "" ? "file://" + root.wallpaper : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: root.width
            sourceSize.height: root.height
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: bg
            blurEnabled: true; blur: 0.75; blurMax: 48
            brightness: -0.12
        }
    }

    // ---- one rounded glass card in the middle ----
    Rectangle {
        id: card
        width: 440; height: 450
        anchors.centerIn: parent
        radius: 32
        color: Qt.rgba(0.06, 0.065, 0.1, 0.55)
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.14)
        opacity: root.appear
        scale: 0.96 + 0.04 * root.appear
        property real shakeX: 0
        transform: Translate { x: card.shakeX }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: card; property: "shakeX"; to: -14; duration: 50 }
            NumberAnimation { target: card; property: "shakeX"; to: 12; duration: 80 }
            NumberAnimation { target: card; property: "shakeX"; to: -7; duration: 70 }
            NumberAnimation { target: card; property: "shakeX"; to: 0; duration: 60 }
        }

        FontLoader { id: catFont; source: Qt.resolvedUrl("Waycat.ttf") }
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 34 }
            spacing: 6
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0
                Text { text: Qt.formatDateTime(root.now, "HH"); color: "#e8ecf6"; font.family: root.font; font.pixelSize: 84; font.weight: Font.DemiBold }
                Text { text: ":"; color: root.accent; font.family: root.font; font.pixelSize: 84; font.weight: Font.DemiBold; bottomPadding: 6 }
                Text { text: Qt.formatDateTime(root.now, "mm"); color: "#e8ecf6"; font.family: root.font; font.pixelSize: 84; font.weight: Font.DemiBold }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(root.now, "dddd, d MMMM")
                color: Qt.rgba(0.9, 0.93, 1, 0.7); font.family: root.font; font.pixelSize: 16
            }
        }

        // running cat
        Item {
            id: cat
            property int frame: 0
            width: 100; height: 80
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 190 }
            Timer { running: true; repeat: true; interval: 135; onTriggered: cat.frame = (cat.frame + 1) % 5 }
            Text { anchors.centerIn: parent; text: String.fromCharCode(65 + cat.frame); color: "#e8ecf6"; font.family: catFont.name; font.pixelSize: 80 }
        }

        // user line
        Row {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 290 }
            spacing: 12
            Rectangle {
                visible: avatar.status === Image.Ready
                width: 44; height: 44; radius: 22; color: "transparent"
                border.width: 2; border.color: root.accent
                Image { id: avatar; anchors { fill: parent; margins: 3 } source: root.face !== "" ? "file://" + root.face : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(96, 96); layer.enabled: true
                    layer.effect: MultiEffect { maskEnabled: true; maskSource: avMask } }
                Rectangle { id: avMask; anchors { fill: parent; margins: 3 } radius: width / 2; visible: false; layer.enabled: true }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text { text: root.user; color: "#e8ecf6"; font.family: root.font; font.pixelSize: 16; font.bold: true }
                Text { text: root.failed ? "wrong password" : root.busy ? "checking..." : "locked"; color: root.failed ? root.danger : Qt.rgba(0.9, 0.93, 1, 0.5); font.family: root.font; font.pixelSize: 12 }
            }
        }

        // password as paw prints
        Rectangle {
            width: parent.width - 64; height: 56; radius: 28
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 370 }
            color: Qt.rgba(0, 0, 0, 0.35)
            border.width: 1; border.color: root.failed ? root.danger : root.accent
            Text {
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 24; right: parent.right; rightMargin: 24 }
                elide: Text.ElideLeft
                horizontalAlignment: Text.AlignHCenter
                text: root.password.length > 0 ? (String.fromCharCode(0xDB80, 0xDFE9) + " ").repeat(root.password.length) : (root.busy ? "checking..." : "password")
                color: root.password.length > 0 ? root.accent : Qt.rgba(1, 1, 1, 0.3)
                font.family: root.password.length > 0 ? root.iconFont : root.font; font.pixelSize: root.password.length > 0 ? 17 : 15
            }
        }
    }

    Text {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 28 }
        text: root.demo ? "demo  -  esc to leave" : "type your password  -  enter to unlock"
        color: Qt.rgba(1, 1, 1, 0.3); font.family: root.font; font.pixelSize: 12
        opacity: root.appear
    }
}
