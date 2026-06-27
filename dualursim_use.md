# Dual URSim + ROS 2 Driver + MoveIt 使用说明

本文档记录从 Docker 启动双 URSim，到使用 `start_dual_ur_driver.sh` 启动左右臂驱动，再到启动 MoveIt，以及最后使用 `stop_dual_ur_driver.sh` 停止驱动的完整流程。

## 1. 系统配置约定

双 URSim 容器配置如下：

| 项目 | 左臂 | 右臂 |
|---|---:|---:|
| 容器名 | `ursim_left` | `ursim_right` |
| URSim IP | `192.168.56.101` | `192.168.56.102` |
| Web VNC | `http://localhost:6081/vnc.html` | `http://localhost:6082/vnc.html` |
| Dashboard 映射端口 | `29991` | `29992` |
| RTDE 映射端口 | `30014` | `30024` |
| External Control Host IP | `192.168.56.1` | `192.168.56.1` |
| External Control Custom Port | `50002` | `50102` |
| ROS_DOMAIN_ID | `101` | `102` |

ROS 工作空间：

```bash
/home/klb/C_library/ur_ws
```

机器人型号：

```bash
ur5e
```

---

## 2. 启动 Docker 服务

首先确认 Docker 服务已启动：

```bash
sudo systemctl start docker
sudo systemctl status docker
```

如果希望 Docker 开机自启：

```bash
sudo systemctl enable docker
```

---

## 3. 启动双 URSim 容器

进入双臂 URSim 的 Docker Compose 目录：

```bash
cd ~/docker/ursim/dualur
```

启动双 URSim：

```bash
sudo docker-compose -f docker-dualur.yml up -d
```

查看容器状态：

```bash
sudo docker ps
```

正常情况下应看到：

```text
ursim_left
ursim_right
```

---

## 4. 打开左右臂 PolyScope 界面

左臂：

```text
http://localhost:6081/vnc.html
```

右臂：

```text
http://localhost:6082/vnc.html
```

进入后分别检查 External Control URCap 是否安装成功。

---

## 5. 配置 External Control

在两个 PolyScope 中进入：

```text
Installation → URCaps → External Control
```

左臂设置：

```text
Host IP:      192.168.56.1
Custom port: 50002
```

右臂设置：

```text
Host IP:      192.168.56.1
Custom port: 50102
```

注意：

- `Host IP` 是运行 ROS 2 driver 的主机 IP。
- `Custom port` 必须与 `ur_robot_driver` 启动时的 `reverse_port` 一致。
- 左右臂的 `Custom port` 不能相同。

---

## 6. 创建并运行 External Control 程序

在左右两个 PolyScope 中分别创建程序：

```text
Program → Structure → URCaps → External Control
```

保存程序，例如：

```text
external_control.urp
```

启动 ROS 2 driver 后，需要在 PolyScope 中点击 `Play` 运行该程序。

---

## 7. 启动双臂 ROS 2 Driver

进入脚本所在目录，例如：

```bash
cd ~/docker/ursim/dualur
```

启动双臂驱动：

```bash
./start_dual_ur_driver.sh
```

该脚本应分别启动：

```text
left  driver → robot_ip=192.168.56.101, reverse_port=50002, ROS_DOMAIN_ID=101
right driver → robot_ip=192.168.56.102, reverse_port=50102, ROS_DOMAIN_ID=102
```

如果需要分别启动，也可以使用：

```bash
./start_ur_driver.sh left
./start_ur_driver.sh right
```

---

## 8. 检查 Driver 是否启动成功

左臂检查：

```bash
export ROS_DOMAIN_ID=101
source /home/klb/C_library/ur_ws/install/setup.bash
ros2 node list
ros2 control list_controllers
```

右臂检查：

```bash
export ROS_DOMAIN_ID=102
source /home/klb/C_library/ur_ws/install/setup.bash
ros2 node list
ros2 control list_controllers
```

如果 driver 正常启动，但机器人仍显示等待连接，检查：

1. PolyScope 中 External Control 程序是否已经点击 `Play`。
2. `Custom port` 是否与 `reverse_port` 一致。
3. `Host IP` 是否为 `192.168.56.1`。
4. 防火墙是否阻止对应端口。

---

## 9. 启动 MoveIt 分别控制左右臂

由于左右臂使用不同的 `ROS_DOMAIN_ID`，MoveIt 也需要分别在对应 domain 中启动。

### 9.1 启动左臂 MoveIt

新开终端：

```bash
export ROS_DOMAIN_ID=101
source /home/klb/C_library/ur_ws/install/setup.bash

ros2 launch ur_moveit_config ur_moveit.launch.py \
  ur_type:=ur5e \
  launch_rviz:=true
```

### 9.2 启动右臂 MoveIt

再新开终端：

```bash
export ROS_DOMAIN_ID=102
source /home/klb/C_library/ur_ws/install/setup.bash

ros2 launch ur_moveit_config ur_moveit.launch.py \
  ur_type:=ur5e \
  launch_rviz:=true
```

这样可以分别打开两个 RViz/MoveIt 实例：

```text
左臂 MoveIt → ROS_DOMAIN_ID=101
右臂 MoveIt → ROS_DOMAIN_ID=102
```
### 9.3 查看rqt控制器

再新开终端（left）：

```bash
export ROS_DOMAIN_ID=101
ros2 run rqt_controller_manager rqt_controller_manager
```

再新开终端（right）：

```bash
export ROS_DOMAIN_ID=102
ros2 run rqt_controller_manager rqt_controller_manager
```
---

## 10. 关闭双臂 Driver

使用停止脚本：

```bash
./stop_dual_ur_driver.sh
```

如果脚本未能完全停止，可手动检查相关进程：

```bash
ps aux | grep ur_control
ps aux | grep ros2
```

必要时手动结束：

```bash
pkill -f ur_control.launch.py
pkill -f ur_robot_driver
```

---

## 11. 关闭双 URSim 容器

进入 Docker Compose 目录：

```bash
cd ~/docker/ursim/dualur
```

关闭双 URSim：

```bash
sudo docker-compose -f docker-dualur.yml down
```

再次确认：

```bash
sudo docker ps
```

如果没有 `ursim_left` 和 `ursim_right`，说明已关闭。

---

## 12. 常用命令汇总

启动双 URSim：

```bash
cd ~/docker/ursim/dualur
sudo docker-compose -f docker-dualur.yml up -d
```

查看容器：

```bash
sudo docker ps
```

打开左臂：

```text
http://localhost:6081/vnc.html
```

打开右臂：

```text
http://localhost:6082/vnc.html
```

启动双臂 driver：

```bash
./start_dual_ur_driver.sh
```

启动左臂 MoveIt：

```bash
export ROS_DOMAIN_ID=101
source /home/klb/C_library/ur_ws/install/setup.bash
ros2 launch ur_moveit_config ur_moveit.launch.py ur_type:=ur5e launch_rviz:=true
```

启动右臂 MoveIt：

```bash
export ROS_DOMAIN_ID=102
source /home/klb/C_library/ur_ws/install/setup.bash
ros2 launch ur_moveit_config ur_moveit.launch.py ur_type:=ur5e launch_rviz:=true
```

停止双臂 driver：

```bash
./stop_dual_ur_driver.sh
```

关闭双 URSim：

```bash
sudo docker-compose -f docker-dualur.yml down
```

---

## 13. 注意事项

1. 左右臂的 External Control `Custom port` 必须不同。
2. PolyScope 中的 `Custom port` 必须与 driver 的 `reverse_port` 一致。
3. 左右臂分别使用不同的 `ROS_DOMAIN_ID`，因此 MoveIt 也要对应设置。
4. 如果要在同一个 MoveIt/RViz 中统一控制双臂，需要改为同一个 `ROS_DOMAIN_ID`，并进一步配置 namespace、tf_prefix 和双臂 MoveIt 配置包。
5. 当前流程适合“左右臂分别独立控制”。
