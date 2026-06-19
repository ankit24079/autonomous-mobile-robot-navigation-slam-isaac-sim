#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"${SCRIPT_DIR}/run_nav2_bringup.sh" &
nav2_pid=$!

cleanup() {
  kill "${nav2_pid}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

: "${NAV2_START_DELAY:=5}"
sleep "${NAV2_START_DELAY}"

"${SCRIPT_DIR}/run_rviz.sh"
