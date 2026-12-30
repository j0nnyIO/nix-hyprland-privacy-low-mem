URL="$1"

host=$(echo "$URL" | sed -E 's|^https?://||; s|/.*||; s|:[0-9]+$||')
WS="websidebar-${host//[^a-zA-Z0-9.-]/-}"
PROFILE="${XDG_CACHE_HOME:-$HOME/.cache}/web-sidebar/${host//[^a-zA-Z0-9.-]/-}"
CHROME="${CHROME_EXECUTABLE:-chromium}"

pid_tree() {
  printf '%s\n' "$1"
  local k
  for k in $(ps -o pid= --ppid "$1" 2>/dev/null); do pid_tree "$k"; done
}

window_open() {
  local json p k
  json=$(hyprctl clients -j) || return 1
  for p in $(pgrep -f -- "--user-data-dir=$PROFILE"); do
    for k in $(pid_tree "$p"); do
      grep -q "\"pid\": *$k," <<<"$json" && return 0
    done
  done
  return 1
}

if ! window_open; then
  "$CHROME" --app="$URL" --user-data-dir="$PROFILE" --profile-directory=websidebar &
  for _ in {1..50}; do
    window_open && break
    sleep 0.2
  done
  window_open && hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:$WS\", follow = false })"
fi

hyprctl dispatch "hl.dsp.workspace.toggle_special(\"$WS\")"
