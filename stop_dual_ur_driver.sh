#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"

for arm in left right; do
  pid_file="$LOG_DIR/${arm}.pid"

  if [[ ! -f "$pid_file" ]]; then
    echo "${arm}: no pid file"
    continue
  fi

  pid="$(cat "$pid_file")"

  if kill -0 "$pid" 2>/dev/null; then
    echo "${arm}: stopping process group ${pid}"

    # kill whole process group
    kill -- "-${pid}" 2>/dev/null || true

    sleep 2

    if kill -0 "$pid" 2>/dev/null; then
      echo "${arm}: force killing process group ${pid}"
      kill -9 -- "-${pid}" 2>/dev/null || true
    fi

    echo "${arm}: stopped"
  else
    echo "${arm}: pid ${pid} is not running"
  fi

  rm -f "$pid_file"
done
