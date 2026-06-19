# Autonomous Mobile Robot Navigation and SLAM in Isaac Sim

This repository presents a ROS 2 Humble autonomous navigation pipeline built on top of NVIDIA Isaac Sim. It combines RGB-D SLAM, occupancy-grid map generation, AMCL localization, and Nav2 path planning into a focused robotics portfolio project for simulation-first autonomy development.

The system uses a Jackal-style four-wheel differential-drive mobile robot with:

- RGB-D perception
- 2D LiDAR
- odometry and TF
- RTAB-Map SLAM
- saved occupancy-grid mapping
- AMCL localization
- Nav2 autonomous navigation

## Overview

This is a focused project repo extracted from a larger Isaac Sim workspace.

- `ros_ws/src/` contains the ROS 2 source packages used by the project
- the repo root contains project launch scripts, configs, maps, RViz assets, and docs
- Isaac Sim itself is expected to be installed separately on the target machine

The workflow is:

1. Start Isaac Sim and press Play.
2. Run RTAB-Map to build a map from RGB-D data.
3. Save the occupancy grid.
4. Launch AMCL localization on the saved map.
5. Launch RViz.
6. Launch Nav2 and send navigation goals.

## Features

- Isaac Sim mobile robot simulation with custom four-wheel differential-drive control
- ROS 2 Humble integration
- RTAB-Map RGB-D SLAM
- occupancy-grid map saving for later localization
- AMCL localization
- Nav2 autonomous navigation
- RViz configuration for map, scan, TF, AMCL, and Nav2 visualization
- shell helpers for SLAM, map saving, localization, navigation, RViz, and combined bringup

## Repository Structure

```text
.
├── README.md
├── config/
│   └── nav2_params.yaml
├── docs/
│   └── system_architecture.md
├── launch/
│   ├── _common.sh
│   ├── run_full_pipeline.sh
│   ├── run_localization.sh
│   ├── run_navigation.sh
│   ├── run_nav2_bringup.sh
│   ├── run_nav2_with_rviz.sh
│   ├── run_rtabmap_rgbd_slam.sh
│   ├── run_rviz.sh
│   └── save_map.sh
├── maps/
│   ├── README.md
│   ├── my_map.pgm
│   └── my_map.yaml
├── ros_ws/
│   └── src/
├── rviz/
│   └── nav2_navigation.rviz
└── scripts/
    ├── build_ros_ws.sh
    ├── camera_test.py
    ├── full_pipeline.sh
    ├── localization.sh
    ├── navigation.sh
    ├── rtabmap_slam.sh
    ├── rviz_nav2.sh
    └── save_map.sh
```

## Main ROS Topics

- `/cmd_vel`
- `/odom`
- `/tf`
- `/scan`
- `/left_rgb`
- `/left_depth`
- `/camera_info_left`
- `/rtabmap/odom`
- `/rtabmap/map`
- `/rtabmap/cloud_map`
- `/map`
- `/amcl_pose`
- `/particle_cloud`

## System Architecture

High-level data flow:

1. Isaac Sim publishes `/odom` and `/tf`.
2. LiDAR publishes `/scan`.
3. The RGB-D camera publishes `/left_rgb`, `/left_depth`, and `/camera_info_left`.
4. RTAB-Map generates SLAM outputs and the map.
5. The saved occupancy grid is reused by AMCL.
6. Nav2 localizes, plans, and publishes `/cmd_vel`.
7. Isaac Sim applies differential-drive wheel commands to the robot.

See [docs/system_architecture.md](docs/system_architecture.md) for the short architecture note.

## Requirements

- Ubuntu 22.04
- ROS 2 Humble
- NVIDIA Isaac Sim installed separately
- `nav2_bringup`
- `nav2_map_server`
- `rtabmap_launch`

Optional but recommended environment variable:

```bash
export ISAAC_SIM_ROOT=/path/to/isaacsim
```

If `ISAAC_SIM_ROOT` is set, the launch helpers will source:

- `${ISAAC_SIM_ROOT}/setup_ros_env.sh`

The helpers always source:

- `/opt/ros/humble/setup.bash`
- `ros_ws/install/setup.bash` when it exists

## Isaac Sim Setup

The robot setup used in this project follows these constraints:

- the robot publishes `/odom` and `/tf`
- LiDAR publishes `/scan`
- LiDAR `frame_id` should be `base_link`
- the base frame used by Nav2 and AMCL is `base_link`

Important LiDAR note:

- `/scan` should use `frame_id: base_link`
- if it uses `sim_lidar`, either fix the Isaac Sim LiDAR helper or publish a static transform:

```bash
ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 base_link sim_lidar
```

Differential-drive controller context from the project:

- controller output format: `[left, right]`
- expanded wheel commands: `[left, left, right, right]`
- joint order:
  - `front_left_wheel_joint`
  - `rear_left_wheel_joint`
  - `front_right_wheel_joint`
  - `rear_right_wheel_joint`
- wheel radius: approximately `0.098 m`
- wheel distance: approximately `0.375 m`

## Build the ROS 2 Workspace

```bash
cd ros_ws
source /opt/ros/humble/setup.bash
colcon build --symlink-install
source install/setup.bash
```

Or use the helper:

```bash
./scripts/build_ros_ws.sh
```

## Start Isaac Sim

Launch Isaac Sim from your local install, then press Play in the simulator.

Example:

```bash
$ISAAC_SIM_ROOT/isaac-sim.sh
```

## RTAB-Map SLAM

The command used in this project for RGB-D SLAM was:

```bash
ros2 launch rtabmap_launch rtabmap.launch.py \
  rtabmap_args:="--delete_db_on_start" \
  rgb_topic:=/left_rgb \
  depth_topic:=/left_depth \
  camera_info_topic:=/camera_info_left \
  frame_id:=base_link \
  approx_sync:=false \
  qos:=2 \
  wait_for_transform:=0.5 \
  use_sim_time:=true \
  rviz:=true
```

Equivalent repo helper:

```bash
./launch/run_rtabmap_rgbd_slam.sh
```

The script can be adapted without editing it:

```bash
export RTABMAP_RGB_TOPIC=/left_rgb
export RTABMAP_DEPTH_TOPIC=/left_depth
export RTABMAP_CAMERA_INFO_TOPIC=/camera_info_left
export RTABMAP_QOS=2
./launch/run_rtabmap_rgbd_slam.sh
```

## Map Saving

The workflow used here saves the RTAB-Map occupancy grid from `/rtabmap/map`.

Project command:

```bash
ros2 run nav2_map_server map_saver_cli -f ~/isaacsim/maps/my_map --ros-args -r map:=/rtabmap/map
```

Repo helper:

```bash
./launch/save_map.sh maps/my_map
```

The checked-in map assets live at:

- [maps/my_map.yaml](maps/my_map.yaml)
- [maps/my_map.pgm](maps/my_map.pgm)

`my_map.pgm` must be stored beside `my_map.yaml`.

Example map YAML:

```yaml
image: my_map.pgm
mode: trinary
resolution: 0.05
origin: [-3.53, -21.7, 0]
negate: 0
occupied_thresh: 0.65
free_thresh: 0.25
```

## AMCL Localization

Localization command that worked in the project:

```bash
ros2 launch nav2_bringup localization_launch.py \
  map:=/absolute/path/to/maps/my_map.yaml \
  use_sim_time:=True \
  params_file:=/absolute/path/to/config/nav2_params.yaml
```

Repo helper:

```bash
./launch/run_localization.sh
```

Important Nav2 and AMCL settings in [config/nav2_params.yaml](config/nav2_params.yaml):

- `base_frame_id: base_link`
- `odom_frame_id: odom`
- `global_frame_id: map`
- `scan_topic: /scan`
- `use_sim_time: true`

## Nav2 Navigation

Navigation command that worked in the project:

```bash
ros2 launch nav2_bringup navigation_launch.py \
  use_sim_time:=True \
  params_file:=/absolute/path/to/config/nav2_params.yaml
```

Repo helper:

```bash
./launch/run_navigation.sh
```

There is also a combined full-stack bringup helper:

```bash
./launch/run_nav2_bringup.sh
```

and a convenience full pipeline helper:

```bash
./launch/run_full_pipeline.sh
```

## RViz Visualization

RViz command that worked:

```bash
rviz2 -d $(ros2 pkg prefix nav2_bringup)/share/nav2_bringup/rviz/nav2_default_view.rviz \
  --ros-args -p use_sim_time:=true
```

Repo helper:

```bash
./launch/run_rviz.sh
```

Checked-in RViz config:

- [rviz/nav2_navigation.rviz](rviz/nav2_navigation.rviz)

Recommended RViz settings:

- Fixed Frame: `map`
- Map topic: `/map`
- Map Reliability: `Reliable`
- Map Durability: `Transient Local`
- LaserScan topic: `/scan`
- LaserScan Reliability: `Best Effort`
- use `2D Pose Estimate` first
- use `Nav2 Goal` after localization becomes active

## Quick Start

Terminal 1: start Isaac Sim and press Play

```bash
$ISAAC_SIM_ROOT/isaac-sim.sh
```

Terminal 2: launch localization

```bash
./launch/run_localization.sh
```

Terminal 3: launch RViz

```bash
./launch/run_rviz.sh
```

Terminal 4: launch Nav2 navigation

```bash
./launch/run_navigation.sh
```

Terminal 5: verify `/cmd_vel`

```bash
source /opt/ros/humble/setup.bash
ros2 topic echo /cmd_vel
```

For map creation instead of navigation, replace Terminal 2 and Terminal 4 with the RTAB-Map SLAM workflow.

## Initial Pose

AMCL does not publish `/amcl_pose` until an initial pose is set.

Set it in RViz with `2D Pose Estimate`, or publish it from the terminal:

```bash
ros2 topic pub --once /initialpose geometry_msgs/msg/PoseWithCovarianceStamped "{header: {frame_id: 'map'}, pose: {pose: {position: {x: 0.0, y: 0.0, z: 0.0}, orientation: {z: 0.0, w: 1.0}}, covariance: [0.25, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.25, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.068]}}"
```

## Verification Commands

Check the LiDAR frame:

```bash
ros2 topic echo /scan --once | grep frame_id
```

Expected:

```text
frame_id: base_link
```

Check localization output:

```bash
ros2 topic echo /amcl_pose --once
```

Expected:

- pose message in `frame_id: map`

Check TF:

```bash
ros2 run tf2_ros tf2_echo map base_link
```

Expected:

- continuous transform output

Check Nav2 output:

```bash
ros2 topic echo /cmd_vel
```

Expected:

- Nav2 publishes velocities after a goal is sent

Check map publication:

```bash
ros2 topic echo /map --once | head -40
```

Expected:

- `OccupancyGrid`
- `frame_id: map`
- valid width, height, and resolution

Optional camera check using the included helper:

```bash
python3 scripts/camera_test.py
```

## Troubleshooting

### `map` frame does not exist

If `map` is missing, neither localization nor navigation can work.

Possible causes:

- RTAB-Map is not running during SLAM
- AMCL is not running during localization
- initial pose has not been set yet

Checks:

```bash
ros2 run tf2_ros tf2_echo map base_link
ros2 topic echo /map --once
```

### AMCL cannot publish pose until initial pose is set

This is expected behavior. AMCL often stays inactive until you seed it.

Fix:

- use `2D Pose Estimate` in RViz
- or publish `/initialpose` from the terminal

### `base_footprint` error

This project previously hit:

- `Couldn't transform from base_link to base_footprint`

Cause:

- default Nav2 parameters expected `base_footprint`

Fix:

- set `base_frame_id: base_link`

That fix is already applied in [config/nav2_params.yaml](config/nav2_params.yaml).

### `sim_lidar` frame error

AMCL may reject scans if the incoming scan frame does not resolve to the robot base.

Cause:

- `/scan` was published with `frame_id: sim_lidar`

Preferred fix:

- configure Isaac Sim LiDAR to use `base_link`

Temporary fix:

```bash
ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 base_link sim_lidar
```

### RViz map not visible

Check:

- Fixed Frame is `map`
- map topic is `/map`
- map display durability is `Transient Local`
- map display reliability is `Reliable`

Also verify that either RTAB-Map or the map server is actually publishing `/map`.

### `/cmd_vel` publishes but the robot does not move

If Nav2 is sending velocity commands but the robot stays still, the issue is usually below Nav2.

Check:

- Isaac Sim is in Play mode
- the differential-drive controller is subscribed correctly
- left/right wheel commands are expanded to `[left, left, right, right]`
- wheel joint order matches:
  - `front_left_wheel_joint`
  - `rear_left_wheel_joint`
  - `front_right_wheel_joint`
  - `rear_right_wheel_joint`
- wheel radius and wheel distance are configured correctly

## Results

This repo does not claim final benchmark performance yet, but it does include preliminary simulation results from RTAB-Map odometry evaluation with `evo`.

Preliminary results from one run:

- ATE RMSE improved to around `1.04 m`
- RPE RMSE around `0.19 m`

These values should be treated as early simulation indicators, not final benchmark claims.

## Future Work

- add a dedicated localization-only RViz profile
- publish the Isaac Sim action graph and controller setup in more detail
- add automated sensor and TF verification launch files
- add repeatable benchmarking scripts for `evo`
- document exact robot controller parameters and wheel tuning
- add screenshots, videos, and architecture diagrams for a stronger portfolio presentation
