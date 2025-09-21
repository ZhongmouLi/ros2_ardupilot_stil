FROM ros:humble-ros-base
# FROM ubuntu:22.04
# 
SHELL ["/bin/bash", "-c"]
USER root
# # Fix GPG conflict BEFORE running apt update
RUN rm -f /etc/apt/sources.list.d/ros2-latest.list && \
    apt update && apt install -y curl gnupg2 lsb-release

# Add new ROS 2 apt source
RUN export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F\" '{print $4}') && \
    curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(lsb_release -cs)_all.deb" && \
    apt install -y /tmp/ros2-apt-source.deb && \
    rm -f /tmp/ros2-apt-source.deb

# Install basic pkgs
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        software-properties-common \
        supervisor wget curl gosu git sudo python3-pip python3-tk iproute2\
        build-essential  lsb-release locales tree vim \
        bash-completion tzdata && \
    apt-get autoclean && \
    apt-get autoremove && \
    rm -rf /var/lib/apt/lists/*


# # Install Ardupilot pkgs specified by /setup/ubuntu.sh
# COPY ardupilot/Tools/environment_install/install-prereqs-ubuntu.sh /setup/install-prereqs-ubuntu.sh

# RUN ls -l /setup && cat /setup/install-prereqs-ubuntu.sh && \
#     chmod +x /setup/install-prereqs-ubuntu.sh

# Create non-root user with home directory
RUN useradd -m -s /bin/bash ardupilotros2 \
 && echo "ardupilotros2 ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
 && usermod -a -G dialout ardupilotros2


# Switch to non-root user
USER ardupilotros2


# ← Add these two lines:
ENV USER=ardupilotros2 \
    HOME=/home/ardupilotros2 \
    SKIP_AP_COMPLETION_ENV=1

# RUN /setup/install-prereqs-ubuntu.sh -y


# Set correct permissions for home directory
# RUN mkdir -p /home/ardupilotros2/ros2_ws/src && \
#     chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2/ros2_ws && \
#     chmod -R 755 /home/ardupilotros2/ros2_ws

# # COPY ardupilot /home/ardupilotros2/ardupilot

# # Set up ros2_ws workspace and fix ownership
# RUN mkdir -p /home/ardupilotros2/ros2_ws/src && \
#     chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2/ros2_ws



RUN mkdir -p /home/ardupilotros2/ros2_ws/src && \
    chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2/ros2_ws
# Set working directory inside the user's home
WORKDIR /home/ardupilotros2

# Initialize the ros2_ws workspace
# RUN /bin/bash -c "source /opt/ros/humble/setup.bash && colcon build"
