# 灵蛇智采机器人

面向 ROS 2 Jazzy 的原生（非 Docker）开发工作区。本目录用于开发和仿真；构建脚本只扫描 `src/` 中的 ROS 包，构建产物统一生成在根目录的 `build/`、`install/`、`log/`。树莓派实机集成由独立的 `autonomous_system/` 仓库管理，两套工作区各自构建。

## 目录结构

```text
.
├── src/            # 通过 repos/joho_snake_robot.repos 导入的 ROS 2 仓库
├── firmware/       # STM32F407 固件仓库
├── simulation/     # 仿真资源与工具仓库
├── repos/          # 开发工作区的 vcstool 清单
├── autonomous_system/ # 独立的树莓派实机集成仓库，不由本仓库跟踪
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

该命令只克隆缺失仓库，不会覆盖已有仓库的分支或本地修改。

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

开发工作区的外部仓库由 `repos/joho_snake_robot.repos` 管理。实机工作区的外部仓库由 `autonomous_system/repos/autonomous.repos` 管理，并通过 `autonomous.lock.repos` 固定版本。两套工作区使用独立检出，共用功能仓库的现有远端；不要在清单之外随意增加克隆路径。

## 实机集成工作区

远端：`git@gitlab.xmutros2snake.com:xmut/autonomous_system.git`。在本开发工作区中将其克隆到 `autonomous_system/`，即可通过多根工作区入口查看；树莓派上可直接克隆到 `~/autonomous_system`，无需克隆外层开发工作区。

详细范围和导入方式见 [实机集成说明](autonomous_system/README.md)。当前实机集成仅完成目录与版本清单组织，未修改功能代码，也不代表实机控制链路已经接通。两套工作区均使用 `--base-paths src` 构建，不要从外层目录递归扫描整个目录树。
