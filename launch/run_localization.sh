#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_common.sh"

source_project_env
require_cmd ros2

# Override these to adapt map/config locations without editing the script.
: "${NAV2_MAP:=maps/my_map.yaml}"
: "${NAV2_PARAMS:=config/nav2_params.yaml}"

MAP_FILE="$(resolve_path "${NAV2_MAP}")"
PARAMS_FILE="$(resolve_path "${NAV2_PARAMS}")"

ros2 launch nav2_bringup localization_launch.py \
  map:="${MAP_FILE}" \
  use_sim_time:=True \
  params_file:="${PARAMS_FILE}"
