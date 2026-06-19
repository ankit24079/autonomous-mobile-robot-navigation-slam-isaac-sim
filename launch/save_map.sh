#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_common.sh"

source_project_env
require_cmd ros2

# By default we save the occupancy grid produced by RTAB-Map.
OUTPUT_PREFIX="${1:-maps/my_map}"
OUTPUT_PREFIX="$(resolve_path "${OUTPUT_PREFIX}")"
: "${MAP_SOURCE_TOPIC:=/rtabmap/map}"

mkdir -p "$(dirname "${OUTPUT_PREFIX}")"

ros2 run nav2_map_server map_saver_cli \
  -f "${OUTPUT_PREFIX}" \
  --ros-args \
  -r map:="${MAP_SOURCE_TOPIC}" \
  -p use_sim_time:=true
