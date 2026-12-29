#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
THEME_ROOT="$ROOT/themes"
STATE="$ROOT/active-theme"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/waybar"
LOG="$LOG_DIR/waybar.log"

valid_theme() {
    case "$1" in classic|float|islands) return 0 ;; *) return 1 ;; esac
}

read_theme() {
    local value="classic"
    if [[ -r "$STATE" ]]; then
        IFS= read -r value < "$STATE" || true
    fi
    valid_theme "$value" || value=classic
    printf '%s' "$value"
}

launch_theme() {
    local theme="$1"
    valid_theme "$theme" || { echo "Unknown Waybar style: $theme" >&2; return 2; }
    local dir="$THEME_ROOT/$theme"
    [[ -r "$dir/config.jsonc" && -r "$dir/style.css" ]] || {
        echo "Incomplete Waybar style: $theme" >&2
        return 2
    }
    mkdir -p "$LOG_DIR"
    exec waybar --config "$dir/config.jsonc" --style "$dir/style.css" >>"$LOG" 2>&1
}

restart_bar() {
    local old_theme="$1"
    if systemctl --user cat waybar.service >/dev/null 2>&1; then
        systemctl --user reset-failed waybar.service >/dev/null 2>&1 || true
        if systemctl --user restart waybar.service; then
            sleep 0.5
            systemctl --user is-active --quiet waybar.service && return 0
        fi
        echo "systemd restart failed; restoring $old_theme" >&2
        return 1
    fi

    pkill -x waybar >/dev/null 2>&1 || true
    launch_theme "$(read_theme)" &
    local pid=$!
    sleep 1
    kill -0 "$pid" 2>/dev/null
}

if [[ "${1:-}" == "--launch" ]]; then
    launch_theme "$(read_theme)" || exit $?
    exit 0
fi

if [[ "${1:-}" == "--restart" ]]; then
    current="$(read_theme)"
    restart_bar "$current" || exit 1
    exit 0
fi

previous="$(read_theme)"
if [[ "${1:-}" == "--set" ]]; then
    next="${2:-}"
    valid_theme "$next" || { echo "Usage: $0 --set classic|float|islands" >&2; exit 2; }
else
    items=()
    for entry in \
        'classic|Classic — Original' \
        'float|Float — Barra flutuante' \
        'islands|Islands — Ilhas independentes'; do
        id="${entry%%|*}"
        label="${entry#*|}"
        [[ "$id" == "$previous" ]] && label="$label  ● ativo"
        items+=("$id|$label")
    done

    selection="$(printf '%s\n' "${items[@]#*|}" | rofi -dmenu -i -p 'Waybar' -format s)"
    [[ -n "$selection" ]] || exit 0
    case "$selection" in
        'Classic — Original'*) next=classic ;;
        'Float — Barra flutuante'*) next=float ;;
        'Islands — Ilhas independentes'*) next=islands ;;
        *) exit 0 ;;
    esac
fi
[[ "$next" == "$previous" ]] && exit 0

# Change state atomically. If the service cannot restart, revert both state and process.
state_tmp="$STATE.tmp.$$"
printf '%s\n' "$next" > "$state_tmp"
mv -f -- "$state_tmp" "$STATE"
if ! restart_bar "$previous"; then
    printf '%s\n' "$previous" > "$state_tmp"
    mv -f -- "$state_tmp" "$STATE"
    if systemctl --user cat waybar.service >/dev/null 2>&1; then
        systemctl --user reset-failed waybar.service >/dev/null 2>&1 || true
        systemctl --user restart waybar.service || true
    else
        pkill -x waybar >/dev/null 2>&1 || true
        launch_theme "$previous" >/dev/null 2>&1 &
    fi
    notify-send 'Waybar style' "Could not apply $next; restored $previous" -u critical 2>/dev/null || true
    exit 1
fi
notify-send 'Waybar style' "Applied: $next" -t 2000 2>/dev/null || true
