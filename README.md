# ddzz1

A floating, rounded Quickshell desktop for Hyprland with a terminal feel and a running cat.

- floating bar with popups: Wi-Fi, Bluetooth, volume, battery, clock, media, quick controls
- launcher with web search, clipboard history
- notification popups and panel, volume / brightness OSD
- fullscreen power menu and wallpaper picker
- card-style session lock screen (PAM), hyprlock fallback
- `ddzz1` CLI for settings and control

## Install

```sh
git clone https://github.com/davidovicbtw/ddzz1
cd ddzz1
./install.sh
```

Then add the `dofile(...)` line the installer prints to your `hyprland.lua`. It does not edit your config.

## Usage

```sh
ddzz1 run --replace
ddzz1 list                     # all settings
ddzz1 set accent=#8fd3d6 radius=14
ddzz1 popup wifi
ddzz1 lockdemo                 # preview the lock screen
```

Keys: `SUPER+Space` launcher, `SUPER+G` wallpapers, `SUPER+K` power, `SUPER+L` lock, `SUPER+V` clipboard.

## Requirements

Hyprland (Lua config), Quickshell, awww, hyprlock, Python + Pillow, kitty, NetworkManager, BlueZ, brightnessctl, wl-clipboard, cliphist, fd, grim, slurp, libnotify, power-profiles-daemon, PipeWire, JetBrainsMono Nerd Font.

The "ultra" performance toggle calls an optional `ddultra` script that is specific to my laptop and is not included.

Tested on one Arch laptop. The installer has not been run on a clean system.

## Credits

`Waycat.ttf` is distributed under the SIL Open Font License. Everything else is MIT.

## License

MIT
