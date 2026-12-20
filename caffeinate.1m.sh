#!/bin/bash
#
# <xbar.title>Caffeinate</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.desc>On/off toggle that keeps the Mac awake using caffeinate.</xbar.desc>
# <xbar.dependencies>bash,caffeinate</xbar.dependencies>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
#
# Turning it on starts `caffeinate -dis` in the background and records its pid.
# Turning it off stops that process. The state lives in the pid file, so it
# survives plugin refreshes and SwiftBar restarts; a pid file whose process is
# gone (or is no longer caffeinate) counts as off and is cleaned up.

STATE_DIR="$HOME/Library/Caches/caffeinate-swiftbar"
PID_FILE="$STATE_DIR/caffeinate.pid"

# Succeed if the given pid is a running caffeinate process.
is_caffeinate() {
  local comm
  comm=$(ps -p "$1" -o comm= 2>/dev/null)
  [ "${comm##*/}" = "caffeinate" ]
}

# Print the pid of our running caffeinate, or nothing if it is not running.
running_pid() {
  local pid
  [ -f "$PID_FILE" ] || return 1
  pid=$(cat "$PID_FILE" 2>/dev/null)
  case "$pid" in
    '' | *[!0-9]*) rm -f "$PID_FILE"; return 1 ;;
  esac
  if is_caffeinate "$pid"; then
    echo "$pid"
    return 0
  fi
  rm -f "$PID_FILE"
  return 1
}

turn_on() {
  local pid i
  running_pid >/dev/null && return 0
  mkdir -p "$STATE_DIR"
  /usr/bin/caffeinate -dis </dev/null >/dev/null 2>&1 &
  pid=$!
  for i in 1 2 3 4 5 6 7 8 9 10; do
    is_caffeinate "$pid" && break
    sleep 0.1
  done
  echo "$pid" >"$PID_FILE"
}

turn_off() {
  local pid
  pid=$(running_pid) && kill "$pid" 2>/dev/null
  rm -f "$PID_FILE"
}

case "$1" in
  on) turn_on; exit 0 ;;
  off) turn_off; exit 0 ;;
esac

if running_pid >/dev/null; then
  echo "On | sfimage=cup.and.saucer.fill"
  echo "---"
  echo "Turn Off | bash=\"$0\" param1=off terminal=false refresh=true"
else
  echo "Off | sfimage=cup.and.saucer"
  echo "---"
  echo "Turn On | bash=\"$0\" param1=on terminal=false refresh=true"
fi
