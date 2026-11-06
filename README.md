# Embodied AI Camera Container

This folder starts three Intel RealSense cameras from the image published in the Fraunhofer GitLab container registry.

Image:

```text
container-registry.gitlab.cc-asp.fraunhofer.de/ipa326/ros_training_workspaces/docker_compose_ros2:jazzy-realsense-2026-06-11
```

## 1. Registry login

If the image is private, log in first:

```bash
docker login container-registry.gitlab.cc-asp.fraunhofer.de
```

Use your GitLab username and a token with registry access.

## 2. Check camera serials

On the host:

```bash
rs-enumerate-devices -s
```

Current configured cameras:

```text
camera_1 -> Intel RealSense D435  -> 236522071516
camera_2 -> Intel RealSense D435I -> 419522073259
camera_3 -> Intel RealSense D435I -> 346122070507
```

The RealSense ROS wrapper expects the serial values with a leading underscore:

```bash
_236522071516
_419522073259
_346122070507
```

## 3. Set environment

From this folder:

```bash
source set_camera_env.sh
```

The helper has two stream profile presets:

```bash
source set_camera_env.sh vga  # 640x480@30, default
source set_camera_env.sh hd   # 1280x720@30
```

If the serials change, edit `set_camera_env.sh`.

## 4. Start all cameras

```bash
docker compose up
```

This also starts the static transform for `camera_3_link`.

To run in the background:

```bash
docker compose up -d
```

## 5. Start one camera

```bash
docker compose up realsense_1
```

or:

```bash
docker compose up realsense_2
```

or:

```bash
docker compose up realsense_3
```

To start camera 3 with its static transform:

```bash
docker compose up realsense_3 realsense_3_static_tf
```

## 6. Verify ROS topics

In a ROS 2 Jazzy shell on the host with matching DDS settings:

```bash
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
ros2 topic list | grep camera_
```

Expected topic roots:

```text
/camera/camera_1/...
/camera/camera_2/...
/camera/camera_3/...
```

## 7. Verify camera 3 TF

The `realsense_3_static_tf` service publishes this static transform:

```bash
ros2 run tf2_ros static_transform_publisher \
  --x -0.570655 --y -0.302514 --z 1.097543 \
  --qx -0.347795 --qy 0.369624 --qz 0.587607 --qw 0.630186 \
  --frame-id base_link \
  --child-frame-id camera_3_link
```

Check that camera 3 is connected to the robot TF tree:

```bash
ros2 run tf2_ros tf2_echo base_link camera_3_link
```

## 8. Stop

```bash
docker compose down
```
