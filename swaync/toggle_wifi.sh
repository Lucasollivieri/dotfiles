#!/usr/bin/env bash
set -u

if ! command -v nmcli >/dev/null 2>&1; then
    notify-send -u normal -t 4000 "Wi-Fi" "nmcli não está instalado"
    exit 1
fi

if [ "$(nmcli radio wifi 2>/dev/null)" = "enabled" ]; then
    nmcli radio wifi off && notify-send -t 2500 "Wi-Fi" "Desativado"
else
    nmcli radio wifi on && notify-send -t 2500 "Wi-Fi" "Ativado"
fi
