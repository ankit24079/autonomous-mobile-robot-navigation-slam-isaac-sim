#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_common.sh"

source_project_env
require_cmd ros2

: "${NAV2_MAP:=maps/my_map.yaml}"
: "${NAV2_PARAMS:=config/nav2_params.yaml}"
: "${NAV2_USE_COMPOSITION:=False}"
: "${NAV2_AUTOSTART:=True}"

MAP_FILE="$(resolve_path "${NAV2_MAP}")"
PARAMS_FILE="$(resolve_path "${NAV2_PARAMS}")"

ros2 launch nav2_bringup bringup_launch.py \
  use_sim_time:=True \
  autostart:="${NAV2_AUTOSTART}" \
  use_composition:="${NAV2_USE_COMPOSITION}" \
  map:="${MAP_FILE}" \
  params_file:="${PARAMS_FILE}"
