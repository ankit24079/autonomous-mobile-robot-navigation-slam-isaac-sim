# Maps

This folder stores the occupancy grid used by AMCL and Nav2.

Checked-in example:
- `my_map.yaml`
- `my_map.pgm`

Save a fresh map after RTAB-Map SLAM:

```bash
./launch/save_map.sh maps/my_map
```

Nav2 will load the YAML file, and the YAML will reference the matching `.pgm` image automatically.
