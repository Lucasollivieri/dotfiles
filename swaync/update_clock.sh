#!/usr/bin/env bash
set -u

BASE_CONFIG="$HOME/.config/swaync/config.json"
RUN_DIR="${XDG_RUNTIME_DIR:-/run/user/$UID}/swaync"
RUNTIME_CONFIG="$RUN_DIR/config.json"
INTERVAL=5
UPDATE_CACHE_TTL=900
LAST_RX=0 LAST_TX=0 LAST_SAMPLE=0 LAST_CPU_TOTAL=0 LAST_CPU_IDLE=0 LAST_UPDATES="--" LAST_UPDATE_CHECK=0
mkdir -p "$RUN_DIR"

sum_net_bytes() {
  local direction="$1"
  local file="/sys/class/net/${NET_IFACE:-lo}/statistics/${direction}_bytes"
  [ -r "$file" ] || { printf '0\n'; return; }
  cat "$file"
}
format_rate() {
  awk -v b="$1" 'BEGIN {if(b>=125000) printf "%.1f Mb/s",b*8/1000000; else if(b>=1250) printf "%.0f Kb/s",b*8/1000; else printf "%.0f b/s",b*8}'
}
cpu_sample() {
  awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8, $5+$6}' /proc/stat
}

update_once() {
  [ -f "$RUNTIME_CONFIG" ] || cp "$BASE_CONFIG" "$RUNTIME_CONFIG"
  local now clock date_text updates cpu cpu_total cpu_idle cpu_delta_total cpu_delta_idle ram disk rx tx elapsed down up net net_iface wifi_state bt_state vpn_state dnd_state wifi_active bt_active vpn_active dnd_active mic_active update_output tmp
  now=$(date +%s)
  clock=$(date '+%H:%M')
  date_text=$(LC_ALL=pt_BR.UTF-8 date '+%A, %d de %B' 2>/dev/null || date '+%A, %d %B')
  date_text="${date_text^}"
  date_text=${date_text//Monday/segunda-feira}; date_text=${date_text//Tuesday/terça-feira}; date_text=${date_text//Wednesday/quarta-feira}; date_text=${date_text//Thursday/quinta-feira}; date_text=${date_text//Friday/sexta-feira}; date_text=${date_text//Saturday/sábado}; date_text=${date_text//Sunday/domingo}
  date_text=${date_text//January/janeiro}; date_text=${date_text//February/fevereiro}; date_text=${date_text//March/março}; date_text=${date_text//April/abril}; date_text=${date_text//May/maio}; date_text=${date_text//June/junho}; date_text=${date_text//July/julho}; date_text=${date_text//August/agosto}; date_text=${date_text//September/setembro}; date_text=${date_text//October/outubro}; date_text=${date_text//November/novembro}; date_text=${date_text//December/dezembro}
  if [ $((now-LAST_UPDATE_CHECK)) -ge "$UPDATE_CACHE_TTL" ]; then
    if command -v checkupdates >/dev/null 2>&1; then
      if update_output=$(checkupdates 2>/dev/null); then LAST_UPDATES=$(printf '%s\n' "$update_output" | awk 'NF{n++} END{print n+0}'); fi
    else LAST_UPDATES="unavailable"; fi
    LAST_UPDATE_CHECK=$now
  fi
  updates=$LAST_UPDATES
  read -r cpu_total cpu_idle < <(cpu_sample)
  cpu=0
  if [ "$LAST_CPU_TOTAL" -gt 0 ] && [ "$cpu_total" -gt "$LAST_CPU_TOTAL" ]; then
    cpu_delta_total=$((cpu_total - LAST_CPU_TOTAL))
    cpu_delta_idle=$((cpu_idle - LAST_CPU_IDLE))
    cpu=$(( (cpu_delta_total - cpu_delta_idle) * 100 / cpu_delta_total ))
  fi
  LAST_CPU_TOTAL=$cpu_total; LAST_CPU_IDLE=$cpu_idle
  ram=$(free | awk '/Mem:/ {printf "%d",$3/$2*100}')
  disk=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5);print $5}')
  net_iface=$(ip route get 1.1.1.1 2>/dev/null | awk 'NR==1 {for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')
  NET_IFACE="${net_iface:-lo}"
  rx=$(sum_net_bytes rx); tx=$(sum_net_bytes tx); down=0; up=0
  if [ "$LAST_SAMPLE" -gt 0 ] && [ "$rx" -ge "$LAST_RX" ] && [ "$tx" -ge "$LAST_TX" ]; then
    elapsed=$((now-LAST_SAMPLE)); [ "$elapsed" -gt 0 ] || elapsed=1
    down=$(((rx-LAST_RX)/elapsed)); up=$(((tx-LAST_TX)/elapsed))
  fi
  LAST_RX=$rx; LAST_TX=$tx; LAST_SAMPLE=$now
  net=$(printf '↓%s\n↑%s' "$(format_rate "$down")" "$(format_rate "$up")")
  wifi_active=false; wifi_state="Desativado"
  if [ "$(nmcli radio wifi 2>/dev/null)" = "enabled" ]; then
    wifi_state="Desconectado"
    if nmcli -t -f TYPE connection show --active 2>/dev/null | grep -qx 802-11-wireless; then
      wifi_active=true; wifi_state="Conectado"
    fi
  fi
  bt_active=false; bt_state="Desativado"
  if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then bt_active=true; bt_state="Ativo"; fi
  vpn_active=false; vpn_state="Desconectada"
  if nmcli -t -f TYPE connection show --active 2>/dev/null | grep -Eq '^(vpn|wireguard)$'; then vpn_active=true; vpn_state="Conectada"; fi
  dnd_active=false; dnd_state="Desativado"
  case "$(swaync-client -D 2>/dev/null | tr '[:upper:]' '[:lower:]')" in *true*|*enabled*|*on*) dnd_active=true; dnd_state="Ativado" ;; esac
  mic_active=true; wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q MUTED && mic_active=false || true
  tmp=$(mktemp -p "$RUN_DIR" swaync-update.XXXXXX) || return 1
  if jq --arg clock "$clock" --arg date "$date_text" --arg cpu "$cpu" --arg ram "$ram" --arg disk "$disk" --arg net "$net" --arg updates "$updates" --arg wifi "$wifi_state" --arg bt "$bt_state" --arg vpn "$vpn_state" --arg dnd "$dnd_state" --arg wifi_active "$wifi_active" --arg bt_active "$bt_active" --arg vpn_active "$vpn_active" --arg dnd_active "$dnd_active" --arg mic_active "$mic_active" \
    '."widget-config"["buttons-grid#header"].actions[0].label = $clock
     | ."widget-config"["label#date"].text = $date
     | ."widget-config"["buttons-grid#connectivity"].actions[0].label = ("󰖩  Wi-Fi\n" + $wifi)
     | ."widget-config"["buttons-grid#connectivity"].actions[1].label = ("󰂯  Bluetooth\n" + $bt)
     | ."widget-config"["buttons-grid#connectivity"].actions[2].label = ("󰌾  VPN\n" + $vpn)
     | ."widget-config"["buttons-grid#connectivity"].actions[3].label = ("󰍜  Não perturbe\n" + $dnd)
     | ."widget-config"["buttons-grid#connectivity"].actions[0].active = ($wifi_active == "true")
     | ."widget-config"["buttons-grid#connectivity"].actions[1].active = ($bt_active == "true")
     | ."widget-config"["buttons-grid#connectivity"].actions[2].active = ($vpn_active == "true")
     | ."widget-config"["buttons-grid#connectivity"].actions[3].active = ($dnd_active == "true")
     | ."widget-config"["buttons-grid#shortcuts"].actions[1].active = ($mic_active == "true")
     | ."widget-config"["buttons-grid#sysinfo-grid"].actions[0].label = ("CPU\n" + $cpu + "%")
     | ."widget-config"["buttons-grid#sysinfo-grid"].actions[1].label = ("RAM\n" + $ram + "%")
     | ."widget-config"["buttons-grid#sysinfo-grid"].actions[2].label = ("DISCO\n" + $disk + "%")
     | ."widget-config"["buttons-grid#sysinfo-grid"].actions[3].label = ("REDE\n" + $net)' \
    "$RUNTIME_CONFIG" > "$tmp"; then
    mv "$tmp" "$RUNTIME_CONFIG"
    # Reloading config rebuilds GTK widgets. While the panel is visible that
    # resets the native volume scale before its PulseAudio listener reconnects,
    # leaving the thumb at 0 despite the real sink volume. Keep runtime data
    # current, but defer GTK reconstruction until the panel has been closed.
    if ! hyprctl layers -j 2>/dev/null | jq -e '.. | objects | select(.namespace? == "swaync-control-center")' >/dev/null 2>&1; then
      swaync-client --reload-config >/dev/null 2>&1 || true
    fi
  else rm -f "$tmp"; return 1; fi
}

while true; do update_once || true; sleep "$INTERVAL"; done
