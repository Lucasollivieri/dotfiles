#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COLORS="$SCRIPT_DIR/../../colors/colors.css"
muted="$(awk '$1 == "@define-color" && $2 == "grey0" { gsub(/;/, "", $3); print $3; exit }' "$COLORS")"
[[ -n "$muted" ]] || exit 1

LC_TIME=pt_BR.utf8 date "+<b>%H:%M</b> <span size='smaller' foreground='${muted}'> · %a, %d %b</span>" |
    sed -E 's/( · )([[:alpha:]])/\1\U\2\E/'
