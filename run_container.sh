#!/bin/bash
# Get absolute path with realpath

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
echo "Script directory: $SCRIPT_DIR"
USER_ID=ardupilotros2
echo "User ID: $USER_ID"

xhost +local:docker

Ardupilot_SRC_DIR="${SCRIPT_DIR}/ardupilot"
echo "Ardupilot Source Dir: $Ardupilot_SRC_DIR"

docker run -it --rm --privileged \
            -v "${Ardupilot_SRC_DIR}:/home/ardupilotros2/ros2_ws/src/ardupilot:rw" \
            -v /tmp/.X11-unix:/tmp/.X11-unix:ro \
            -e ROS_DOMAIN_ID=132\
            -e DISPLAY=:0 \
            --network host \
            --name=ros2_ardupilot \
             ros2_ardupilot:latest bash

