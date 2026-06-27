#!/usr/bin/env bash
set -euo pipefail

ARM="${1:-${ARM:-left}}"
UR_WS="${UR_WS:-/home/klb/C_library/ur_ws}"
UR_TYPE="${UR_TYPE:-ur5}"
LAUNCH_RVIZ="${LAUNCH_RVIZ:-false}"

case "$ARM" in
  left)
    ROBOT_IP="${ROBOT_IP:-192.168.56.101}"
    ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-101}"
    REVERSE_PORT="${REVERSE_PORT:-50001}"
    SCRIPT_SENDER_PORT="${SCRIPT_SENDER_PORT:-50002}"
    TRAJECTORY_PORT="${TRAJECTORY_PORT:-50003}"
    SCRIPT_COMMAND_PORT="${SCRIPT_COMMAND_PORT:-50004}"
    ;;
  right)
    ROBOT_IP="${ROBOT_IP:-192.168.56.102}"
    ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-102}"
    REVERSE_PORT="${REVERSE_PORT:-50101}"
    SCRIPT_SENDER_PORT="${SCRIPT_SENDER_PORT:-50102}"
    TRAJECTORY_PORT="${TRAJECTORY_PORT:-50103}"
    SCRIPT_COMMAND_PORT="${SCRIPT_COMMAND_PORT:-50104}"
    ;;
  *)
    echo "Usage: $0 [left|right]" >&2
    exit 2
    ;;
esac

export ROS_DOMAIN_ID

if ss -ltn | grep -q ":${SCRIPT_SENDER_PORT} "; then
  echo "$ARM driver port ${SCRIPT_SENDER_PORT} is already listening."
  ss -ltnp | grep -E ":(${REVERSE_PORT}|${SCRIPT_SENDER_PORT}|${TRAJECTORY_PORT}|${SCRIPT_COMMAND_PORT}) " || true
  exit 0
fi

set +u
source "$UR_WS/install/setup.bash"
set -u

exec ros2 launch ur_robot_driver ur_control.launch.py \
  ur_type:="$UR_TYPE" \
  robot_ip:="$ROBOT_IP" \
  launch_rviz:="$LAUNCH_RVIZ" \
  reverse_port:="$REVERSE_PORT" \
  script_sender_port:="$SCRIPT_SENDER_PORT" \
  trajectory_port:="$TRAJECTORY_PORT" \
  script_command_port:="$SCRIPT_COMMAND_PORT"
