#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_common.sh"

source_project_env
require_cmd ros2

# Adapt these environment variables if your Isaac Sim topic names differ.
: "${RTABMAP_FRAME_ID:=base_link}"
: "${RTABMAP_ODOM_TOPIC:=/odom}"
: "${RTABMAP_SCAN_TOPIC:=/scan}"
: "${RTABMAP_RGB_TOPIC:=/left_rgb}"
: "${RTABMAP_DEPTH_TOPIC:=/left_depth}"
: "${RTABMAP_CAMERA_INFO_TOPIC:=/camera_info_left}"
: "${RTABMAP_DB_PATH:=${REPO_ROOT}/maps/rtabmap.db}"
: "${RTABMAP_ARGS:=--delete_db_on_start}"
: "${RTABMAP_APPROX_SYNC:=false}"
: "${RTABMAP_QOS:=2}"
: "${RTABMAP_WAIT_FOR_TRANSFORM:=0.5}"
: "${RTABMAP_RVIZ:=true}"
: "${RTABMAP_SUBSCRIBE_SCAN:=false}"

ros2 launch rtabmap_launch rtabmap.launch.py \
  use_sim_time:=true \
  frame_id:="${RTABMAP_FRAME_ID}" \
  odom_topic:="${RTABMAP_ODOM_TOPIC}" \
  subscribe_scan:="${RTABMAP_SUBSCRIBE_SCAN}" \
  scan_topic:="${RTABMAP_SCAN_TOPIC}" \
  rgb_topic:="${RTABMAP_RGB_TOPIC}" \
  depth_topic:="${RTABMAP_DEPTH_TOPIC}" \
  camera_info_topic:="${RTABMAP_CAMERA_INFO_TOPIC}" \
  depth:=true \
  approx_sync:="${RTABMAP_APPROX_SYNC}" \
  qos:="${RTABMAP_QOS}" \
  wait_for_transform:="${RTABMAP_WAIT_FOR_TRANSFORM}" \
  rtabmap_viz:=false \
  rviz:="${RTABMAP_RVIZ}" \
  database_path:="${RTABMAP_DB_PATH}" \
  args:="${RTABMAP_ARGS}"
