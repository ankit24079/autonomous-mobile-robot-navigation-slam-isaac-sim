#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
readonly SCRIPT_DIR
readonly REPO_ROOT

: "${ROS_DISTRO:=humble}"
: "${ISAAC_SIM_ROOT:=}"
: "${RMW_IMPLEMENTATION:=rmw_fastrtps_cpp}"
export ROS_DISTRO
export ISAAC_SIM_ROOT
export RMW_IMPLEMENTATION

source_if_exists() {
  local file="$1"
  if [[ -f "${file}" ]]; then
    # shellcheck disable=SC1090
    source "${file}"
  fi
}

require_cmd() {
  local cmd="$1"
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "Missing required command: ${cmd}" >&2
    exit 1
  fi
}

source_project_env() {
  local ros_setup="/opt/ros/${ROS_DISTRO}/setup.bash"
  if [[ ! -f "${ros_setup}" ]]; then
    echo "ROS 2 ${ROS_DISTRO} was not found at ${ros_setup}" >&2
    exit 1
  fi

  source "${ros_setup}"
  if [[ -n "${ISAAC_SIM_ROOT}" ]]; then
    source_if_exists "${ISAAC_SIM_ROOT}/setup_ros_env.sh"
  fi

  if [[ -f "${REPO_ROOT}/ros_ws/install/setup.bash" ]]; then
    # shellcheck disable=SC1091
    source "${REPO_ROOT}/ros_ws/install/setup.bash"
  else
    echo "Warning: ${REPO_ROOT}/ros_ws/install/setup.bash was not found." >&2
    echo "Build the ROS 2 workspace first if you need local packages from ros_ws/src." >&2
  fi
}

resolve_path() {
  local path="$1"
  if [[ "${path}" = /* ]]; then
    printf '%s\n' "${path}"
  else
    printf '%s\n' "${REPO_ROOT}/${path}"
  fi
}
