#!/usr/bin/env bash

# Source this file so the exports remain available to docker compose:
#   source set_camera_env.sh
#   source set_camera_env.sh vga
#   source set_camera_env.sh hd

export VIDEO_GID="$(getent group video | cut -d: -f3)"
export ROS_USER_ID="${ROS_USER_ID:-$(id -u)}"
export ROS_GROUP_ID="${ROS_GROUP_ID:-$(id -g)}"
export RMW_IMPLEMENTATION="${RMW_IMPLEMENTATION:-rmw_cyclonedds_cpp}"
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-0}"
export ROS_AUTOMATIC_DISCOVERY_RANGE="${ROS_AUTOMATIC_DISCOVERY_RANGE:-SUBNET}"

# export REALSENSE_1_SERIAL="_419522073259"
export REALSENSE_1_SERIAL="_117322070913"
export REALSENSE_2_SERIAL="_236522071516"
export REALSENSE_3_SERIAL="_346122070507"


case "${1:-vga}" in
  vga|640x480)
    export REALSENSE_COLOR_PROFILE="640,480,30"
    export REALSENSE_DEPTH_PROFILE="640,480,30"
    ;;
  hd|1280x720)
    export REALSENSE_COLOR_PROFILE="1280,720,30"
    export REALSENSE_DEPTH_PROFILE="1280,720,30"
    ;;
  *)
    echo "Unknown camera profile '$1'. Use one of: vga, hd" >&2
    return 2 2>/dev/null || exit 2
    ;;
esac

echo "VIDEO_GID=${VIDEO_GID}"
echo "ROS_USER_ID=${ROS_USER_ID}"
echo "ROS_GROUP_ID=${ROS_GROUP_ID}"
echo "RMW_IMPLEMENTATION=${RMW_IMPLEMENTATION}"
echo "ROS_DOMAIN_ID=${ROS_DOMAIN_ID}"
echo "ROS_AUTOMATIC_DISCOVERY_RANGE=${ROS_AUTOMATIC_DISCOVERY_RANGE}"
echo "REALSENSE_1_SERIAL=${REALSENSE_1_SERIAL}"
echo "REALSENSE_2_SERIAL=${REALSENSE_2_SERIAL}"
echo "REALSENSE_3_SERIAL=${REALSENSE_3_SERIAL}"
echo "REALSENSE_COLOR_PROFILE=${REALSENSE_COLOR_PROFILE}"
echo "REALSENSE_DEPTH_PROFILE=${REALSENSE_DEPTH_PROFILE}"
