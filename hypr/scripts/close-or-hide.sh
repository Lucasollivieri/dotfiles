#!/bin/sh

# Fecha janelas normalmente, mas oculta o Telegram na workspace especial.
class="$(hyprctl -j activewindow | jq -r '.class // ""' | tr '[:upper:]' '[:lower:]')"

case "$class" in
    *telegram*)
        hyprctl dispatch movetoworkspacesilent special:magic
        ;;
    *)
        hyprctl eval "hl.dispatch(hl.dsp.window.close())"
        ;;
esac
