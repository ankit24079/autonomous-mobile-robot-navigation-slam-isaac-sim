# System Architecture

This project is a mixed Isaac Sim + ROS 2 Humble repository:

- Isaac Sim provides the simulated robot, sensors, and differential-drive control.
- The ROS 2 workspace under `mobile_manipulator_isaac/` provides robot packages and supporting nodes.
- RTAB-Map is used for RGB-D SLAM and occupancy-grid map generation.
- Nav2 provides AMCL localization and autonomous navigation on the saved map.

## Core Data Flow

1. Isaac Sim publishes `/odom`, `/tf`, and `/scan`.
2. The RGB-D camera publishes `/left_rgb`, `/left_depth`, and `/camera_info_left`.
3. RTAB-Map consumes RGB-D data and publishes `/rtabmap/map` plus related SLAM outputs.
4. `map_saver_cli` stores the occupancy grid to `maps/my_map.yaml` and `maps/my_map.pgm`.
5. AMCL localizes the robot on `/map` using `/scan`, `/odom`, and TF.
6. Nav2 publishes `/cmd_vel`, which the Isaac Sim controller converts to left/right wheel targets and expands to all four wheel joints.

## Important Frame Rules

- Robot base frame: `base_link`
- Odometry frame: `odom`
- Global frame: `map`
- LiDAR scans should use `frame_id: base_link`

If `/scan` is published with `frame_id: sim_lidar`, add a static transform or update the Isaac Sim LiDAR helper to publish `base_link` directly.
