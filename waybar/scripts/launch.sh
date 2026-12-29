#!/bin/bash

killall -9 waybar
"$(dirname -- "$(readlink -f -- "$0")")/switch-theme.sh" --restart
systemctl --user restart swaync.service swaync-updater.service
hyprctl reload