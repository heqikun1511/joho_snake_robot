# 灵蛇智采机器人

面向 ROS 2 Jazzy 的原生（非 Docker）开发工作区。所有需要部署到树莓派的功能仓库仅保留在 `autonomous_system/src/`；外层 `src/` 只保留电脑侧上位机与仿真启动仓库。电脑联合构建时扫描这两个互不重复的源码目录，构建产物生成在根目录的 `build/`、`install/`、`log/`；树莓派独立拉取 autonomous 并构建其中的实机包。

## 目录结构

```text
.
├── src/            # 电脑侧 snake_monitoring、snake_sim_bringup
├── firmware/       # STM32F407 固件仓库
├── simulation/     # 仿真资源与工具仓库
├── repos/          # 开发工作区的 vcstool 清单
├── autonomous_system/ # 独立实机集成仓库；其 src 是实机功能源码唯一位置
├── scripts/        # 原生开发辅助脚本
├── docs/           # 架构、部署与开发文档
└── web-demo/       # 项目静态网站
```

`src/`、`firmware/`、`simulation/` 下的仓库均有各自的 Git 历史；本集成仓库只跟踪清单、脚本和共享文档。Dockerfile、Compose 和容器启动脚本不再是本项目架构的一部分。

## 初始化

```bash
sudo apt install python3-vcstool python3-colcon-common-extensions
./scripts/import_repos.sh
```

该命令先导入电脑侧仓库和 autonomous 集成仓库，再调用 autonomous 的导入脚本按开发清单拉取实机源码。已有目录不强制切换或覆盖；导入不等于更新已有检出。两个导入阶段都不递归初始化历史子模块。此流程需要包含 `clone_all_repos.sh` 的集成仓库版本；本地改动发布前，远端旧版本无法完整复现。

## 构建与运行

本机安装 ROS 2 Jazzy 后：

```bash
./scripts/build.sh
source install/setup.bash
```

构建产物可安全删除后重新生成：

```bash
rm -rf build install log
```

## 更新仓库清单

外层 `repos/joho_snake_robot.repos` 只管理电脑侧仓库、固件和 autonomous 集成仓库。实机功能仓库由 autonomous 内的清单统一定义，并且仅检出到 `autonomous_system/src/`；外层清单不再重复列出这些功能仓库。树莓派使用相同清单，通过 `autonomous.lock.repos` 固定版本。电脑与树莓派通过 Git 远端传递提交，不共享本地未提交内容或构建产物。

## 实机集成工作区

远端：`git@gitlab.xmutros2snake.com:xmut/autonomous_system.git`。在本开发工作区中将其克隆到 `autonomous_system/`，通过单根工作区中的目录树查看；子仓库通过 Git 扫描识别，不再同时作为独立文件夹重复展示。树莓派上可直接克隆到 `~/autonomous_system`，无需克隆外层开发工作区。

电脑打开 `joho_snake_robot.code-workspace`，其中实机功能仓库均指向 `autonomous_system/src/`。外层 `scripts/build.sh` 联合扫描 `src autonomous_system/src`；仅构建实机包时，可进入 autonomous 使用其构建说明。树莓派单独克隆 autonomous 后执行导入脚本，仅扫描它自己的 `src/`。不要在同一终端叠加加载电脑联合构建与 autonomous 独立构建的安装目录；迁移前旧构建产物引用原路径，需要重新构建。详细范围见 [实机集成说明](autonomous_system/README.md)；当前锁定清单仍未收齐最新 LED/SPI 改动，也未经实机验收。
