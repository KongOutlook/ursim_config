#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"

mkdir -p "$LOG_DIR"

start_arm() {
  local arm="$1"
  local log_file="$LOG_DIR/${arm}.log"
  local pid_file="$LOG_DIR/${arm}.pid"

  setsid bash -lc "cd '$ROOT_DIR' && exec ./start_ur_driver.sh '$arm'" \
    > "$log_file" 2>&1 < /dev/null &

  echo "$!" > "$pid_file"
  echo "started ${arm} driver: pid=$(cat "$pid_file") log=$log_file"
}

start_arm left
start_arm right
