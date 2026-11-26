import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// Session lock (ext-session-lock) with the ddzz look. `demo` shows the same UI in a
// normal overlay window instead (for testing; still authenticates through PAM).
Scope {
    id: root
    property bool demo: false
    property string wallpaper: ""
    property string message: ""
    property bool busy: false
    property bool unlocking: false
    readonly property string user: Quickshell.env("USER")
    readonly property string face: Quickshell.env("HOME") + "/.face"
    readonly property bool active: lockLoader.active || demo

    function lockNow() {
        if (active) return;
        unlocking = false; message = "";
        wpFile.reload();
        lockLoader.active = true;
    }
    function showDemo() { if (!active) { unlocking = false; message = ""; wpFile.reload(); demo = true; } }
    function finish() { if (lockLoader.item) lockLoader.item.locked = false; demo = false; busy = false; unlocking = false; message = ""; }

    FileView {
        id: wpFile
        path: Quickshell.env("HOME") + "/.config/ddzz1/wallpaper"
        preload: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.wallpaper = text().trim()
    }

    property string pending: ""
    property int failTick: 0
    PamContext {
        id: pam
        config: "hyprlock"
        user: root.user
        onPamMessage: { if (responseRequired) respond(root.pending); }
        onCompleted: result => {
            root.pending = "";
            root.busy = false;
            if (result === PamResult.Success) root.unlocking = true;
            else root.failTick++;
        }
        onError: { root.busy = false; root.failTick++; }
    }
    function tryPassword(pw) {
        if (busy || unlocking || pw.length === 0) return;
        busy = true; pending = pw;
        if (pam.active) pam.abort();
        pam.start();
    }

    // A fresh WlSessionLock per lock. It is destroyed a moment after unlocking: tearing the surface
    // down in the same tick as the unlock aborts quickshell and leaves the session locked.
    Timer { id: lockTeardown; interval: 400; running: !root.unlocking && lockLoader.item && !lockLoader.item.locked; onTriggered: lockLoader.active = false }
    Loader {
        id: lockLoader
        active: false
        sourceComponent: WlSessionLock {
            locked: true
            WlSessionLockSurface {
                color: "#0b0c10"
                LockView {
                    id: view
                    anchors.fill: parent
                    wallpaper: root.wallpaper
                    user: root.user
                    face: root.face
                    busy: root.busy
                    onSubmit: pw => root.tryPassword(pw)
                    onGone: root.finish()
                    Connections { target: root; function onFailTickChanged() { view.fail(); } function onUnlockingChanged() { if (root.unlocking) view.leave(); } }
                }
            }
        }
    }

    Variants {
        model: root.demo ? Quickshell.screens : []
        delegate: PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "black"
            WlrLayershell.namespace: "ddzz1-lock-demo"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            LockView {
                id: dview
                anchors.fill: parent
                demo: true
                wallpaper: root.wallpaper
                user: root.user
                face: root.face
                busy: root.busy
                onSubmit: pw => root.tryPassword(pw)
                onDismissed: dview.leave()
                onGone: root.finish()
                Connections { target: root; function onFailTickChanged() { dview.fail(); } function onUnlockingChanged() { if (root.unlocking) dview.leave(); } }
            }
        }
    }
}
