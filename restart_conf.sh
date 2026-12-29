#!/bin/bash

killall -9 hyprpaper 2>/dev/null
sleep 0.2
hyprpaper >/dev/null 2>&1 &

killall -9 waybar 2>/dev/null
sleep 0.2
"$HOME/.config/waybar/scripts/switch-theme.sh" --restart >/dev/null 2>&1 &

systemctl --user restart swaync.service swaync-updater.service
