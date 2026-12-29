#!/usr/bin/env bash
set -u

active_vpn="$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | awk -F: '$2 == "vpn" || $2 == "wireguard" {print $1; exit}')"

if [ -n "$active_vpn" ]; then
    nmcli connection down "$active_vpn" >/dev/null 2>&1 && \
        notify-send -t 2500 "VPN" "$active_vpn desconectada"
    exit $?
fi

vpn="$(nmcli -t -f NAME,TYPE connection show 2>/dev/null | awk -F: '$2 == "vpn" || $2 == "wireguard" {print $1; exit}')"
if [ -n "$vpn" ]; then
    if nmcli connection up "$vpn" >/dev/null 2>&1; then
        notify-send -t 2500 "VPN" "$vpn conectada"
        exit 0
    fi
    notify-send -u normal -t 5000 "VPN" "Não foi possível conectar $vpn"
    exit 1
fi

if command -v flatpak >/dev/null 2>&1 && flatpak info com.protonvpn.www >/dev/null 2>&1; then
    flatpak run com.protonvpn.www >/dev/null 2>&1 &
    notify-send -t 3000 "VPN" "Nenhuma VPN do NetworkManager configurada. ProtonVPN aberto."
else
    notify-send -u normal -t 5000 "VPN" "Nenhuma conexão VPN configurada."
fi
exit 1
