#!/usr/bin/env bash
set -euo pipefail

icon_for() {
  case "$1" in
    performance) echo "" ;;  # fa-bolt
    balanced)    echo "" ;;  # fa-scale-balanced
    power-saver) echo "" ;;  # fa-leaf
    *)           echo "" ;;  # fa-gear fallback for future profiles
  esac
}

get_profiles() {
  powerprofilesctl list | awk '/^[[:space:]]*[* -]?[[:space:]]*[a-zA-Z0-9_-]+:[[:space:]]*$/ {
    gsub(/^[[:space:]]*[* -]?[[:space:]]*|:[[:space:]]*$/, "")
    print
  }'
}

select_rofi() {
  local active
  active="$(powerprofilesctl get)"
  local menu=""

  while IFS= read -r prof; do
    local ic mark=""
    ic="$(icon_for "$prof")"
    [[ "$prof" == "$active" ]] && mark="  (active)"
    menu+="${ic}  ${prof}${mark}\n"
  done < <(get_profiles)

  local choice
  choice="$(printf '%b' "$menu" | rofi -dmenu -replace -i -p "Power Profile" -config "$HOME/.config/rofi/config.rasi" || true)"
  [[ -z "$choice" ]] && exit 0

  local selected
  selected="$(echo "$choice" | sed -E 's/^[^a-zA-Z0-9_-]+//; s/[[:space:]]*\(active\)$//')"
  if [[ -n "$selected" ]]; then
    powerprofilesctl set "$selected"
  fi
}

cmd="${1:-}"
[[ -z "$cmd" ]] && exit 1

if [[ "$cmd" == "select" ]]; then
  select_rofi
  exit 0
fi

if [[ "${2:-}" == "set" ]]; then
  powerprofilesctl set "$cmd"
  exit 0
fi

active="$(powerprofilesctl get)"
if [[ "$active" == "$cmd" ]]; then
  printf '{"text": "%s", "tooltip": "%s (active)", "class": "active"}\n' "$cmd" "$cmd"
else
  printf '{"text": "%s", "tooltip": "Switch to %s", "class": "inactive"}\n' "$cmd" "$cmd"
fi