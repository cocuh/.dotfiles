#!/usr/bin/env bash
# Idle inhibitor with a time limit, for the custom/idle-inhibit waybar module.
#
#   idle-inhibit.sh status        JSON for waybar
#   idle-inhibit.sh toggle        off -> on for DEFAULT_MINUTES; on -> off
#   idle-inhibit.sh menu          pick a duration in rofi
#   idle-inhibit.sh start [MIN]   on for MIN minutes; no MIN = until turned off
#   idle-inhibit.sh stop
#
# The inhibitor is a `systemd-inhibit --what=idle` lock, which hypridle honors
# unless ignore_systemd_inhibit is set. Killing systemd-inhibit releases the
# lock and takes its sleep child with it, so the lock ends with the timer.
set -euo pipefail

DEFAULT_MINUTES=30
SIGNAL=9 # keep in sync with "signal" of custom/idle-inhibit in common.jsonc
STATE="${XDG_RUNTIME_DIR:-/tmp}/waybar-idle-inhibit"

ICON_ON="󰅶"
ICON_OFF="󰾪"

# Prints "PID END" when the recorded inhibitor is still running; END is the
# epoch second it expires, or 0 for no limit.
read_state() {
  local pid end
  [[ -r "$STATE" ]] || return 1
  read -r pid end <"$STATE" || return 1
  [[ "$pid" =~ ^[0-9]+$ && "$end" =~ ^[0-9]+$ ]] || return 1
  # The PID may have been reused after the inhibitor exited.
  [[ "$(cat "/proc/$pid/comm" 2>/dev/null)" == systemd-inhibit ]] || return 1
  echo "$pid $end"
}

# The Nix waybar runs as .waybar-wrapped behind its wrapper script, so match
# both names; otherwise the bar only notices on the next interval.
refresh() {
  pkill -RTMIN+"$SIGNAL" -x 'waybar|\.waybar-wrapped' 2>/dev/null || true
}

stop() {
  local pid _end
  if read -r pid _end < <(read_state); then
    kill "$pid" 2>/dev/null || true
  fi
  rm -f "$STATE"
}

start() {
  local minutes="${1:-}" end=0 duration=infinity why="Idle inhibition from waybar"
  if [[ -n "$minutes" ]]; then
    [[ "$minutes" =~ ^[0-9]+$ && "$minutes" -gt 0 ]] || {
      echo "minutes must be a positive integer: $minutes" >&2
      exit 2
    }
    end=$(($(date +%s) + minutes * 60))
    duration=$((minutes * 60))
    why="$why for $minutes min"
  fi
  stop
  systemd-inhibit --what=idle --who=waybar --why="$why" --mode=block \
    sleep "$duration" </dev/null >/dev/null 2>&1 &
  echo "$! $end" >"$STATE"
  disown
}

format_minutes() {
  local m=$1
  if ((m >= 60)); then
    printf '%dh%02dm' $((m / 60)) $((m % 60))
  else
    printf '%dm' "$m"
  fi
}

status() {
  local pid end text tooltip class
  if read -r pid end < <(read_state); then
    class=activated
    if ((end == 0)); then
      text="$ICON_ON"
      tooltip="Idle inhibition ON until turned off"
    else
      # Round up, so the bar shows 1m rather than 0m in the last minute.
      local left=$(((end - $(date +%s) + 59) / 60))
      ((left < 1)) && left=1
      text="$ICON_ON $(format_minutes "$left")"
      tooltip="Idle inhibition ON until $(date -d "@$end" +%H:%M) ($(format_minutes "$left") left)"
    fi
    tooltip="$tooltip\nClick: turn off · Right-click: change duration"
  else
    class=deactivated
    text="$ICON_OFF"
    tooltip="Idle inhibition OFF\nClick: on for $(format_minutes "$DEFAULT_MINUTES") · Right-click: choose duration"
  fi
  printf '{"text":"%s","tooltip":"%s","class":"%s","alt":"%s"}\n' \
    "$text" "$tooltip" "$class" "$class"
}

menu() {
  # label<TAB>minutes; empty minutes = no limit, "off" = stop.
  local options choice minutes
  options=$'10 min\t10\n30 min\t30\n1 hour\t60\n2 hours\t120\n4 hours\t240\nUntil turned off\t\nTurn off\toff'
  choice="$(cut -f1 <<<"$options" | rofi -dmenu -i -p "inhibit idle" -format i)" || return 0
  minutes="$(sed -n "$((choice + 1))p" <<<"$options" | cut -f2)"
  if [[ "$minutes" == off ]]; then
    stop
  else
    start "$minutes"
  fi
}

case "${1:-status}" in
status) status ;;
toggle)
  if read_state >/dev/null; then stop; else start "$DEFAULT_MINUTES"; fi
  refresh
  ;;
menu) menu; refresh ;;
start) start "${2:-}"; refresh ;;
stop) stop; refresh ;;
*)
  echo "usage: $0 [status|toggle|menu|start [MINUTES]|stop]" >&2
  exit 2
  ;;
esac
