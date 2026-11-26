#!/usr/bin/env bash
# ddzz1 installer (Hyprland). Usage: ./install.sh [--uninstall]
set -euo pipefail
cd "$(dirname "$0")"
QS_DIR="$HOME/.config/quickshell/ddzz1"
CFG_DIR="$HOME/.config/ddzz1"
BIN_DIR="$HOME/.local/bin"

if [[ "${1:-}" == "--uninstall" ]]; then
    "$BIN_DIR/ddzz1" stop 2>/dev/null || true
    rm -rf "$QS_DIR" "$CFG_DIR/hypr"
    for f in bin/*; do rm -f "$BIN_DIR/$(basename "$f")"; done
    echo "removed ddzz1 (settings in $CFG_DIR kept; delete the dofile line from your Hyprland config)"
    exit 0
fi

for c in qs hyprctl python3 awww; do command -v "$c" >/dev/null || echo "missing: $c (required)"; done

mkdir -p "$(dirname "$QS_DIR")" "$CFG_DIR/hypr" "$BIN_DIR" "$HOME/Pictures/Wallpapers"
if [[ -e "$QS_DIR" ]]; then mv "$QS_DIR" "$QS_DIR.bak.$(date +%s)"; fi
cp -r quickshell "$QS_DIR"
for f in bin/*; do
    t="$BIN_DIR/$(basename "$f")"
    if [[ -e "$t" ]] && ! cmp -s "$f" "$t"; then cp "$t" "$t.bak.$(date +%s)"; fi
    install -m755 "$f" "$t"
done
[[ -f "$CFG_DIR/hyprlock.conf" ]] || cp config/hyprlock.conf "$CFG_DIR/"
cp hypr/ddzz1.lua "$CFG_DIR/hypr/"

cat <<MSG

Done. Add this line to your hyprland.lua:
  dofile(os.getenv("HOME") .. "/.config/ddzz1/hypr/ddzz1.lua")
Then start it with: ddzz1 run
Wallpapers go in ~/Pictures/Wallpapers.
MSG
