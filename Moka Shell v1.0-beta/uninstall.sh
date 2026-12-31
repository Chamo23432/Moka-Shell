#!/usr/bin/env bash
set -u
read -rp "Remove Moka? [y/N] " a
[[ $a == [yY]* ]] || exit 0

qs -c moka kill 2>/dev/null
[[ -f ~/.config/hypr/hyprland.lua ]] && sed -i '/-- moka-begin/,/-- moka-end/d' ~/.config/hypr/hyprland.lua
sudo rm -f /etc/udev/rules.d/70-moka-touchpad.rules
rm -f ~/.local/bin/moka
rm -rf ~/.config/quickshell/moka
echo "Moka removed. Installed packages were kept."
