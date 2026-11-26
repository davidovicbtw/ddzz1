//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "singletons"

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                id: scope
                required property var modelData
                Strut { modelData: scope.modelData }
                Bar { modelData: scope.modelData }
                Launcher { modelData: scope.modelData }
                PowerMenu { modelData: scope.modelData }
                Wallpaper { modelData: scope.modelData }
            }
        }
    }
    Lock { id: lockScreen }

    // idle: lock first, then switch the screen off a little later; any input wakes it
    IdleMonitor {
        enabled: Config.lockAfter > 0
        timeout: Config.lockAfter
        onIsIdleChanged: if (isIdle) lockScreen.lockNow()
    }
    IdleMonitor {
        enabled: Config.screenOffAfter > 0
        timeout: Config.screenOffAfter
        onIsIdleChanged: Quickshell.execDetached(["hyprctl", "dispatch", isIdle ? 'hl.dsp.dpms({ action = "off" })' : 'hl.dsp.dpms({ action = "on" })'])
    }
    Osd {}
    Clipboard {}
    Loader { active: Config.notifications; source: "Toasts.qml" }

    IpcHandler {
        target: "ddzz1"
        function ping(): string { return "pong"; }
        function launcher(): void { Ui.toggleLauncher(); }
        function search(text: string): void { if (text.trim() === "v") Ui.toggleClipboard(); else Ui.openLauncher(text); }
        function dnd(on: string): void { Notifs.dnd = (on === "true"); }
        function media(): void { Ui.request("ctrl"); }
        function popup(name: string): void {
            if (name === "") Ui.close();
            else Ui.request(name);
        }
        function lock(): void { lockScreen.lockNow(); }
        function lockdemo(): void { lockScreen.showDemo(); }
        function clipboard(): void { Ui.toggleClipboard(); }
        function osd(kind: string): void {
            if (kind === "bright") { Brightness.refresh(); Brightness.osdPending = true; }
        }
        function power(): void { Ui.togglePower(); }
        function wallpaper(): void { Ui.wallQuery = ""; Ui.toggleWallpaper(); }
        function wallsearch(text: string): void { Ui.wallQuery = text; Ui.wallpaper = false; Ui.togglePowerOff(); Ui.wallpaper = true; }
    }
}
