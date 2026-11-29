#!/usr/bin/env bash

set -u

notify_bt() {
    notify-send -u normal -t 5000 "Bluetooth" "$1"
}

has_controller() {
    bluetoothctl list 2>/dev/null | grep -q '^Controller '
}

connected_device() {
    bluetoothctl devices Connected 2>/dev/null | awk '/^Device / {print $2; exit}'
}

# Optional override for systems with more than one paired device:
# BLUETOOTH_DEVICE can contain the headset MAC address.
target_device="${BLUETOOTH_DEVICE:-}"

systemctl is-active --quiet bluetooth.service || \
    systemctl start bluetooth.service 2>/dev/null || true

if rfkill list bluetooth 2>/dev/null | grep -q "Soft blocked: yes"; then
    rfkill unblock bluetooth 2>/dev/null || true
fi

# Some UGreen adapters need a USB reset after being disconnected. Never wait
# for an interactive sudo password from a SwayNC button.
if ! has_controller; then
    if systemctl cat reset-ugreen-bluetooth.service >/dev/null 2>&1; then
        timeout 5s sudo -n systemctl start reset-ugreen-bluetooth.service >/dev/null 2>&1 || true
    elif command -v usbreset >/dev/null 2>&1 && lsusb 2>/dev/null | grep -q '0a12:0001'; then
        timeout 5s sudo -n usbreset 0a12:0001 >/dev/null 2>&1 || true
    fi

    for _ in {1..10}; do
        has_controller && break
        sleep 0.5
    done
fi

if ! has_controller; then
    notify_bt "Nenhum adaptador Bluetooth foi detectado. Conecte o UGreen e tente novamente."
    exit 1
fi

bluetoothctl power on >/dev/null 2>&1 || true

# Clicking an already-connected Bluetooth button disconnects that device.
current_device="$(connected_device)"
if [ -n "$current_device" ]; then
    bluetoothctl disconnect "$current_device" >/dev/null 2>&1 || true
    notify_bt "Bluetooth desconectado"
    exit 0
fi

# Use the configured device when supplied. Otherwise, prefer a paired audio
# device and fall back to the first paired device.
if [ -z "$target_device" ]; then
    first_paired=""
    while read -r kind mac _; do
        [ "$kind" = "Device" ] || continue
        [ -n "${mac:-}" ] || continue
        [ -n "$first_paired" ] || first_paired="$mac"
        if bluetoothctl info "$mac" 2>/dev/null | grep -qiE 'Icon: audio|Name:.*(head|fone|bud|airpod|sound|speaker)'; then
            target_device="$mac"
            break
        fi
    done < <(bluetoothctl devices Paired 2>/dev/null)
    target_device="${target_device:-$first_paired}"
fi

if [ -z "$target_device" ]; then
    notify_bt "Nenhum dispositivo pareado. Pareie o fone pelo Blueman primeiro."
    blueman-manager >/dev/null 2>&1 &
    exit 1
fi

device_name="$(bluetoothctl info "$target_device" 2>/dev/null | sed -n 's/^\s*Name: //p' | head -n1)"
device_name="${device_name:-$target_device}"
notify_bt "Conectando a $device_name…"

if timeout 15s bluetoothctl connect "$target_device" >/dev/null 2>&1; then
    if bluetoothctl info "$target_device" 2>/dev/null | grep -q 'Connected: yes'; then
        notify_bt "$device_name conectado"
        exit 0
    fi
fi

notify_bt "Não foi possível conectar a $device_name. Verifique se o fone está ligado e pareado."
exit 1
