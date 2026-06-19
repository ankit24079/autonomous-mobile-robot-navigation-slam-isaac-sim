#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_common.sh"

source_project_env
require_cmd ros2

: "${RVIZ_CONFIG:=rviz/nav2_navigation.rviz}"
RVIZ_FILE="$(resolve_path "${RVIZ_CONFIG}")"

ros2 launch nav2_bringup rviz_launch.py \
  use_sim_time:=True \
  rviz_config:="${RVIZ_FILE}"
