#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Convenience launcher for localization + navigation + RViz.
# You still need to set the AMCL initial pose in RViz before navigation can localize reliably.
"${SCRIPT_DIR}/run_localization.sh" &
localization_pid=$!

"${SCRIPT_DIR}/run_navigation.sh" &
navigation_pid=$!

cleanup() {
  kill "${navigation_pid}" 2>/dev/null || true
  kill "${localization_pid}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

: "${NAV2_START_DELAY:=5}"
sleep "${NAV2_START_DELAY}"

"${SCRIPT_DIR}/run_rviz.sh"
