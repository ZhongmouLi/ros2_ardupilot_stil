FROM ros:humble-ros-base
# FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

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


# Install system dependencies
RUN apt-get update && apt-get install --no-install-recommends -y \
    build-essential ccache g++ gawk git make wget sudo \
    software-properties-common python3 python3-pip python3-dev \
    python3-setuptools python3-numpy python3-psutil python3-future \
    cmake libasio-dev libtinyxml2-dev ca-certificates curl gnupg \
    lsb-release openjdk-11-jdk gradle \
    netcat-openbsd iproute2 iputils-ping \
    socat screen minicom bc \
    net-tools gdb lsof pkg-config libgtk-3-dev vim tree default-jre \
    && rm -rf /var/lib/apt/lists/*


# Install Python packages
RUN pip3 install --no-cache-dir -U \
    "numpy<2.0" \
    future lxml pexpect empy==3.3.4 pymavlink pyserial pyudev \
    matplotlib geocoder geopy pyproj dronekit mavproxy


# Create non-root user ardupilotros2 with home directory
RUN useradd -m -s /bin/bash ardupilotros2 \
 && echo "ardupilotros2 ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
 && usermod -a -G dialout ardupilotros2

# create ros2_ws directory and give ownership to non-root user
RUN mkdir -p /home/ardupilotros2/ros2_ws/src && \
    chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2/ros2_ws


ENV USER=ardupilotros2 \
    HOME=/home/ardupilotros2 \
    SKIP_AP_COMPLETION_ENV=1

# Clone micro-ROS-Agent into ros2_ws/src
WORKDIR /home/ardupilotros2/ros2_ws


# Install micro-ROS-Agent
RUN  git clone --recursive -b humble https://github.com/micro-ROS/micro-ROS-Agent.git ./src/micro_ros_agent

# Install ROS 2 dependencies for micro-ROS-Agent
RUN apt update && rosdep update && \
    source /opt/ros/humble/setup.bash && \
    rosdep install --from-paths src --ignore-src -r -y

# Install Micro-XRCE-DDS-Gen
RUN git clone --recurse-submodules https://github.com/ardupilot/Micro-XRCE-DDS-Gen.git ./src/Micro-XRCE-DDS-Gen \
    && cd ./src/Micro-XRCE-DDS-Gen \
    && ./gradlew assemble

# Update PATH to include microxrceddsgen
ENV PATH="${HOME}/ros2_ws/src/Micro-XRCE-DDS-Gen/scripts:${PATH}"

# build ardupilot 
COPY ardupilot ./src/ardupilot

RUN cd ./src/ardupilot \
    && source ~/.bashrc \
    && ./waf distclean \
    && ./waf configure --board sitl --enable-DDS \
    && ./waf copter


ENV PATH="${HOME}/ros2_ws/src/ardupilot/Tools/autotest:${PATH}"
ENV PATH="${HOME}/ros2_ws/src/ardupilot/build/sitl/bin:${PATH}"
ENV PATH="/usr/local/bin:/usr/bin:${PATH}"
ENV PYTHONPATH="${HOME}/ros2_ws/src/ardupilot/Tools/autotest"
ENV ARDUPILOT_DDS=1
ENV AP_DDS_UDP_PORT=2019

RUN mkdir -p /home/ardupilotros2/.ros/log && \
    chown -R ardupilotros2:ardupilotros2 /home/ardupilotros2/.ros
    
# build ros_ws
RUN bash -c "source /opt/ros/humble/setup.bash && colcon build --parallel-workers 4"

RUN echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc && \
    echo 'source ~/ros2_ws/install/setup.bash' >> ~/.bashrc

USER ardupilotros2
CMD ["bash"]