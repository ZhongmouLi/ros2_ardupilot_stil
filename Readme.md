

distclean


```bash
    ardupilotros2@Robot:~/ros2_ws/src$ git clone --recursive -b humble https://github.com/micro-ROS/micro-ROS-Agent.git micro_ros_agent
    Cloning into 'micro_ros_agent'...
    remote: Enumerating objects: 1404, done.
    remote: Counting objects: 100% (441/441), done.
    remote: Compressing objects: 100% (127/127), done.
    remote: Total 1404 (delta 399), reused 314 (delta 314), pack-reused 963 (from 2)
    Receiving objects: 100% (1404/1404), 304.42 KiB | 1.32 MiB/s, done.
    Resolving deltas: 100% (711/711), done.
```

we can see
```bash
    ardupilotros2@Robot:~/ros2_ws/src$ ls
    ardupilot  micro_ros_agent
```

```bash
    ardupilotros2@Robot:~/ros2_ws$ sudo apt update && rosdep update
```


```bash
    ardupilotros2@Robot:~/ros2_ws$ source /opt/ros/humble/setup.bash
    ardupilotros2@Robot:~/ros2_ws$ rosdep install --from-paths src --ignore-src -r -y
```

```bash
    ardupilotros2@Robot:~/ros2_ws$ sudo apt install default-jre -y
    ardupilotros2@Robot:~/ros2_ws$ git clone --recurse-submodules https://github.com/ardupilot/Micro-XRCE-DDS-Gen.git src/Micro-XRCE-DDS-Gen
    ardupilotros2@Robot:~/ros2_ws$ cd/src/Micro-XRCE-DDS-Gen
    ardupilotros2@Robot:~/ros2_ws/src/Micro-XRCE-DDS-Gen$ ./gradlew assemble
    ardupilotros2@Robot:~/ros2_ws/src/Micro-XRCE-DDS-Gen$ echo "export PATH=\$PATH:$PWD/scripts" >> ~/.bashrc
```


```bash
    ardupilotros2@Robot:~/ros2_ws/src/Micro-XRCE-DDS-Gen$ ./gradlew assemble
    Downloading https://services.gradle.org/distributions/gradle-7.6-bin.zip
    ...........10%............20%...........30%............40%............50%...........60%............70%............80%...........90%............100%

    Welcome to Gradle 7.6!

    Here are the highlights of this release:
    - Added support for Java 19.
    - Introduced `--rerun` flag for individual task rerun.
    - Improved dependency block for test suites to be strongly typed.
    - Added a pluggable system for Java toolchains provisioning.

    For more details see https://docs.gradle.org/7.6/release-notes.html

    Starting a Gradle Daemon (subsequent builds will be faster)
```

```bash
    Downloading https://services.gradle.org/distributions/gradle-7.6-bin.zip
    ...........10%............20%...........30%............40%............50%...........60%............70%............80%...........90%............100%

    Welcome to Gradle 7.6!

    Here are the highlights of this release:
    - Added support for Java 19.
    - Introduced `--rerun` flag for individual task rerun.
    - Improved dependency block for test suites to be strongly typed.
    - Added a pluggable system for Java toolchains provisioning.

    For more details see https://docs.gradle.org/7.6/release-notes.html

    Starting a Gradle Daemon (subsequent builds will be faster)
```


```bash
     ardupilotros2@Robot:~/ros2_ws$ ./src/ardupilot/Tools/environment_install/install-prereqs-ubuntu.sh -y
```

. ~/.profile






```bash

ardupilotros2@Robot:~/ros2_ws/src/ardupilot/Arducopter$ sim_vehicle.py --console --map -w
```


```bash
Waf: Leaving directory `/home/ardupilotros2/ros2_ws/src/ardupilot/build/sitl'

BUILD SUMMARY
Build directory: /home/ardupilotros2/ros2_ws/src/ardupilot/build/sitl
Target          Text (B)  Data (B)  BSS (B)  Total Flash Used (B)  Free Flash (B)  External Flash Used (B)
----------------------------------------------------------------------------------------------------------
bin/arducopter   4185840    193853   224416               4379693  Not Applicable  Not Applicable    g     

'build' finished successfully (3m27.645s)
SIM_VEHICLE: Using defaults from (../Tools/autotest/default_params/copter.parm)
SIM_VEHICLE: Run ArduCopter
SIM_VEHICLE: "/home/ardupilotros2/ros2_ws/src/ardupilot/Tools/autotest/run_in_terminal_window.sh" "ArduCopter" "/home/ardupilotros2/ros2_ws/src/ardupilot/build/sitl/bin/arducopter" "-S" "-w" "--model" "+" "--speedup" "1" "--slave" "0" "--defaults" "../Tools/autotest/default_params/copter.parm" "--sim-address=127.0.0.1" "-I0"
SIM_VEHICLE: Run MavProxy
SIM_VEHICLE: "mavproxy.py" "--out" "127.0.0.1:14550" "--master" "tcp:127.0.0.1:5760" "--sitl" "127.0.0.1:5501" "--map" "--console"
RiTW: Starting ArduCopter : /home/ardupilotros2/ros2_ws/src/ardupilot/build/sitl/bin/arducopter -S -w --model + --speedup 1 --slave 0 --defaults ../Tools/autotest/default_params/copter.parm --sim-address=127.0.0.1 -I0
Connect tcp:127.0.0.1:5760 source_system=255
Loaded module console

(mavproxy.py:18936): dbind-WARNING **: 21:45:46.312: Couldn't connect to accessibility bus: Failed to connect to socket /run/user/1000/at-spi/bus_0: No such file or directory
/home/ardupilotros2/.local/lib/python3.10/site-packages/MAVProxy/modules/mavproxy_map/mp_tile.py:622: UserWarning: pkg_resources is deprecated as an API. See https://setuptools.pypa.io/en/latest/pkg_resources.html. The pkg_resources package is slated for removal as early as 2025-11-30. Refrain from using this package or pin to Setuptools<81.
  import pkg_resources

(mavproxy.py:18941): dbind-WARNING **: 21:45:46.424: Couldn't connect to accessibility bus: Failed to connect to socket /run/user/1000/at-spi/bus_0: No such file or directory
Loaded module map

```



```bash
ardupilotros2@Robot:~/ros2_ws/src/ardupilot$ ./waf configure --board sitl --enable-DDS
ardupilotros2@Robot:~/ros2_ws/src/ardupilot$  ./waf build
```

```bash
ardupilotros2@Robot:~/ros2_ws/$ colcon build
```

```bash
ardupilotros2@Robot:~/ros2_ws/$ source install/setup.bash
```

```bash
ros2 launch ardupilot_sitl sitl_dds_udp.launch.py transport:=udp4 synthetic_clock:=True wipe:=False model:=quad speedup:=1 slave:=0 instance:=0 defaults:=$(ros2 pkg prefix ardupilot_sitl)/share/ardupilot_sitl/config/default_params/copter.parm,$(ros2 pkg prefix ardupilot_sitl)/share/ardupilot_sitl/config/default_params/dds_udp.parm sim_address:=127.0.0.1 master:=tcp:127.0.0.1:5760 sitl:=127.0.0.1:5501
```


Launch QGroundControl and set parameter `DDS_ENABLE=1` and `DDS_DOMAIN_ID=YOUR_ID`

Then,

