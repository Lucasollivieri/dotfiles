#!/usr/bin/env bash
# Rofi script mode: delegate all Waybar state/restart work to the existing selector.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
SWITCH="$ROOT/waybar/scripts/switch-theme.sh"
STATE="$ROOT/waybar/active-theme"
active=classic
[[ -r "$STATE" ]] && IFS= read -r active < "$STATE" || true

if [[ "${ROFI_RETV:-0}" == 1 ]]; then
  case "${ROFI_INFO:-}" in
    classic|float|islands) exec "$SWITCH" --set "$ROFI_INFO" ;;
    *) exit 0 ;;
  esac
fi

classic_label='󰍹  Classic — Estilo original'
float_label='󰖯  Float — Barra flutuante unificada'
islands_label='󰄾  Islands — Três ilhas independentes'
case "$active" in
  classic) classic_label+="  ·  ATIVO" ;;
  float) float_label+="  ·  ATIVO" ;;
  islands) islands_label+="  ·  ATIVO" ;;
esac
printf '%s\0info\x1fclassic\n' "$classic_label"
printf '%s\0info\x1ffloat\n' "$float_label"
printf '%s\0info\x1fislands\n' "$islands_label"
printf '\0message\x1fTema ativo: %s  ·  Enter aplica  ·  Esc volta  ·  modos: Ctrl+Tab / Shift+→\n' "$active"
