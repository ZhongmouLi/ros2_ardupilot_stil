FROM ros:humble-ros-base
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC
SHELL ["/bin/bash", "-c"]
USER root

# ... (keep all your apt installs, pip installs, etc.) ...
# Add new ROS 2 apt source
RUN export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F\" '{print $4}') && \
    curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(lsb_release -cs)_all.deb" && \
    apt install -y /tmp/ros2-apt-source.deb && \
    rm -f /tmp/ros2-apt-source.deb

# Install basic pkgs
# RUN apt-get update && \
#     DEBIAN_FRONTEND=noninteractive apt-get install -y \
#         software-properties-common \
#         supervisor wget curl gosu git sudo python3-pip python3-tk iproute2\
#         build-essential  lsb-release locales tree vim \
#         bash-completion tzdata && \
#     apt-get autoclean && \
#     apt-get autoremove && \
#     rm -rf /var/lib/apt/lists/*

# Install system dependencies
RUN apt-get update && apt-get install --no-install-recommends -y \
    build-essential ccache g++ gawk git make wget sudo \
    software-properties-common python3 python3-pip python3-dev \
    python3-setuptools python3-numpy python3-psutil python3-future \
    cmake libasio-dev libtinyxml2-dev ca-certificates curl gnupg \
    lsb-release openjdk-11-jdk gradle \
    netcat-openbsd iproute2 iputils-ping \
    socat screen minicom bc \
    net-tools gdb lsof pkg-config libgtk-3-dev vim tree\
    && rm -rf /var/lib/apt/lists/*


# Install Python packages
RUN pip3 install --no-cache-dir -U \
    "numpy<2.0" \
    future lxml pexpect empy==3.3.4 pymavlink pyserial pyudev \
    matplotlib geocoder geopy pyproj dronekit mavproxy

# Install mavproxy modules map and console

RUN apt update && apt install -y \
    libsdl2-2.0-0 \
    libgtk-3-0 \
    libnotify4 \
    libgstreamer1.0-0 \
    libgstreamer-plugins-base1.0-0 \
    libsdl2-2.0-0 \
    libsecret-1-0

RUN pip3 install matplotlib opencv-python PyYAML pyserial prompt_toolkit \
    -f https://extras.wxpython.org/wxPython4/extras/linux/gtk3/ubuntu-22.04 wxPython

# Create non-root user ardupilotros2 with home directory
RUN useradd -m -s /bin/bash ardupilotros2 \
 && echo "ardupilotros2 ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
 && usermod -a -G dialout ardupilotros2

# Create ros2_ws directory and give ownership to non-root user
RUN mkdir -p /home/ardupilotros2/ros2_ws/src && \
    chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2

# Install rosdep as root (needs root privileges)
#RUN rosdep update

# ===== SWITCH TO NON-ROOT USER EARLY =====
USER ardupilotros2
WORKDIR /home/ardupilotros2/ros2_ws

ENV USER=ardupilotros2 \
    HOME=/home/ardupilotros2 \
    SKIP_AP_COMPLETION_ENV=1


# Install micro-ROS-Agent (now creates files owned by ardupilotros2)
RUN git clone --recursive -b humble https://github.com/micro-ROS/micro-ROS-Agent.git ./src/micro_ros_agent

# Install ROS 2 dependencies
RUN bash -c "sudo apt update && rosdep update && source /opt/ros/humble/setup.bash && \
    rosdep install --from-paths src --ignore-src -r -y"

# Install Micro-XRCE-DDS-Gen
RUN git clone --recurse-submodules https://github.com/ardupilot/Micro-XRCE-DDS-Gen.git ./src/Micro-XRCE-DDS-Gen \
    && cd ./src/Micro-XRCE-DDS-Gen \
    && ./gradlew assemble

# Update PATH to include microxrceddsgen
ENV PATH="${HOME}/ros2_ws/src/Micro-XRCE-DDS-Gen/scripts:${PATH}"

# Copy ardupilot with correct ownership using --chown flag
COPY --chown=ardupilotros2:ardupilotros2 ardupilot ./src/ardupilot

# Build ardupilot
RUN cd ./src/ardupilot \
    && ./waf distclean \
    && ./waf configure --board sitl --enable-dds \
    && ./waf copter

ENV PATH="${HOME}/ros2_ws/src/ardupilot/Tools/autotest:${PATH}"
ENV PATH="${HOME}/ros2_ws/src/ardupilot/build/sitl/bin:${PATH}"
ENV PATH="/usr/local/bin:/usr/bin:${PATH}"
ENV PYTHONPATH="${HOME}/ros2_ws/src/ardupilot/Tools/autotest"
ENV ARDUPILOT_DDS=1
ENV AP_DDS_UDP_PORT=2019

# Create log directory
RUN mkdir -p /home/ardupilotros2/.ros/log

# Build ros_ws (creates build/install/log with correct ownership)
RUN bash -c "source /opt/ros/humble/setup.bash && colcon build --parallel-workers 4"

# Setup bashrc
RUN echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc && \
    echo 'source ~/ros2_ws/install/setup.bash' >> ~/.bashrc

CMD ["bash"]
