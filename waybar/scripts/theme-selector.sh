#!/usr/bin/env bash
# Backward-compatible entry point for the Waybar style selector.
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
exec "$ROOT/scripts/switch-theme.sh" "$@"
