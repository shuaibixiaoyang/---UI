# QGroundControl 自定义地面站 UI

一款基于 QGroundControl 的无人机地面站定制项目，面向 MAVLink 无人机的连接管理、飞行监控、任务规划、编队协同、通信状态、日志回放与车辆状态管理。项目在保留 QGroundControl 核心飞控能力的基础上，增加了自定义工作台界面和定制构建能力，适合用于无人机教学、行业应用演示、地面站二次开发和企业级 UI 定制。

---

## 功能概览

| 分类 | 功能 |
|------|------|
| **飞行控制** | 飞行视图、地图显示、起飞/降落/返航/暂停等引导动作、遥测数据显示 |
| **设备连接** | 串口、UDP、TCP 等链路管理，支持多机连接与活动车辆切换 |
| **任务规划** | 航点任务、测绘任务、地理围栏、返航点、任务上传与下载 |
| **车辆配置** | PX4 / ArduPilot 参数管理、固件升级、传感器校准、飞行模式配置 |
| **自定义 UI** | 工作台主页、连接工作区、通信工作区、编队工作区、车辆状态工作区、日志回放工作区 |
| **地图与显示** | 飞行地图、航迹显示、车辆图标、任务图层、三维查看器资源 |
| **日志与分析** | MAVLink 日志下载、日志回放、消息查看、地理标记与飞行数据分析 |
| **多平台构建** | Windows、Linux、macOS、Android、iOS 构建配置与部署脚本 |
| **国际化** | 多语言翻译资源，包含中文翻译文件 |
| **定制构建** | `custom/` 目录提供品牌、图标、颜色、控件和插件级定制入口 |

---

## 项目结构

```text
qgroundcontrol/
├── CMakeLists.txt                 # 主构建入口，启用 Qt/CMake 自动处理
├── cmake/                         # CMake 模块、平台预设和打包脚本
├── custom/                        # 自定义构建示例与品牌化资源
│   ├── src/                       # CustomPlugin、固件插件、飞行界面覆盖
│   ├── res/                       # 自定义图标、Logo、控件资源
│   ├── android/                   # Android 定制资源
│   └── cmake/                     # 自定义构建覆盖配置
├── src/                           # 主程序源码
│   ├── UI/                        # 自定义地面站工作台界面
│   │   ├── MainWindow.qml         # 顶层主窗口
│   │   ├── GroundStationWorkbench.qml
│   │   ├── ConnectionWorkspace.qml
│   │   ├── CommunicationWorkspace.qml
│   │   ├── FormationWorkspace.qml
│   │   ├── VehicleStatusWorkspace.qml
│   │   └── LogReplayWorkspace.qml
│   ├── FlightDisplay/             # 飞行视图、工具条、仪表和引导动作
│   ├── FlightMap/                 # 地图组件与地图图层
│   ├── MissionManager/            # 任务规划和任务项管理
│   ├── Vehicle/                   # 车辆对象、遥测、命令和状态管理
│   ├── Comms/                     # 通信链路、串口、UDP/TCP 管理
│   ├── FirmwarePlugin/            # PX4 / ArduPilot 固件插件
│   ├── AutoPilotPlugins/          # 自动驾驶仪配置页面
│   ├── QmlControls/               # QML 通用控件
│   ├── VideoManager/              # 视频接收与显示
│   └── Viewer3D/                  # 三维查看器相关资源
├── resources/                     # 字体、图片、QML 资源和通用资源
├── translations/                  # 国际化翻译文件
├── docs/                          # 用户文档和说明资源
├── deploy/                        # 各平台部署、安装包和打包脚本
├── android/                       # Android 工程配置
├── test/                          # 单元测试和功能测试
└── tools/                         # 开发辅助脚本
```

---

## 技术架构

### 构建系统

项目使用 CMake 作为主构建系统，Qt 的 MOC/UIC/RCC 自动处理已在顶层配置中启用。

```text
CMake → Qt 6 → QGroundControl Core → Custom Plugin/UI → Platform Package
```

### 核心技术

| 技术 | 要求/版本 | 用途 |
|------|-----------|------|
| Qt | 6.8.3 | GUI、QML、网络、位置、串口、图形渲染 |
| CMake | 3.25+ | 跨平台构建与安装配置 |
| C++ | C++20 | 核心业务逻辑和插件实现 |
| QML | Qt Quick / Qt Quick Controls | 主界面、飞行视图和自定义工作台 |
| MAVLink | 随项目集成 | 飞控通信协议 |
| GStreamer / QtMultimedia | 按平台启用 | 视频流接收与显示 |

### 子模块

| 子模块 | 路径 | 用途 |
|--------|------|------|
| ArduPilot Parameter Repository | `src/FirmwarePlugin/APM/ArduPilot-Parameter-Repository` | ArduPilot 参数元数据 |

克隆项目后建议使用：

```bash
git submodule update --init --recursive
```

---

## 环境要求

### Windows

| 项目 | 要求 |
|------|------|
| 操作系统 | Windows 10/11 64-bit |
| 编译器 | 推荐 MSVC 2022 64-bit |
| Qt | Qt 6.8.3 |
| 构建工具 | CMake 3.25+、Ninja 或 Visual Studio 生成器 |

### Linux

| 项目 | 要求 |
|------|------|
| 操作系统 | Ubuntu 22.04+ 或同等发行版 |
| 编译器 | GCC 11+ / Clang 14+ |
| Qt | Qt 6.8.3 |
| 构建工具 | CMake 3.25+、Ninja、ccache 可选 |

### macOS

| 项目 | 要求 |
|------|------|
| 操作系统 | macOS 12+ |
| 编译器 | Apple Clang（Xcode Command Line Tools） |
| Qt | Qt 6.8.3 |
| 构建工具 | CMake 3.25+、Ninja |

### Android / iOS

移动端构建需要额外配置 Qt 移动端组件、SDK/NDK、签名证书和平台部署参数。Android 构建的最低 SDK 在 CMake 配置中按构建选项设置，常规构建默认使用 Android Min SDK 28。

---

## 编译与运行

### Windows（Qt Creator 推荐）

1. 安装 Qt 6.8.3，并勾选 MSVC 2022 64-bit 组件。
2. 安装 Visual Studio 2022 C++ 桌面开发工具。
3. 打开 Qt Creator。
4. 选择项目根目录的 `CMakeLists.txt`。
5. 选择 `Qt 6.8.3 MSVC 64-bit` Kit。
6. 配置并构建项目。
7. 运行生成的 QGroundControl 可执行文件。

### Windows（命令行）

```powershell
cmake -S . -B build/windows -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/windows --config Release
```

### Linux / macOS

```bash
git submodule update --init --recursive
cmake -S . -B build/desktop -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build/desktop --config Release
```

---

## IDE 配置

### Qt Creator

1. 打开 Qt Creator → **File** → **Open File or Project**。
2. 选择根目录 `CMakeLists.txt`。
3. 选择 Qt 6.8.3 对应 Kit。
4. 点击 **Configure Project**。
5. 使用左下角运行按钮启动程序。

### Visual Studio Code

推荐安装以下扩展：

- C/C++
- CMake Tools
- Qt/QML 相关语法插件

在 VS Code 中选择 CMake Kit 后执行 Configure、Build 和 Run。

---

## 自定义 UI 需求

本项目的自定义界面集中在 `src/UI/`，目标是把传统 QGroundControl 的飞行、配置、通信、编队和日志能力组织为更清晰的地面站工作区。

| 工作区 | 需求说明 |
|--------|----------|
| 工作台主页 | 提供地面站核心功能入口，统一导航到连接、通信、编队、状态和日志模块 |
| 连接工作区 | 管理飞控连接、链路状态、连接参数和活动设备 |
| 通信工作区 | 展示通信链路状态、数据收发情况和连接健康度 |
| 编队工作区 | 为多机协同、编队状态展示和后续编队控制扩展预留界面 |
| 车辆状态工作区 | 展示电池、GPS、飞行模式、姿态、告警和关键遥测数据 |
| 日志回放工作区 | 支持日志回放入口和飞行过程复盘展示 |

---

## 代码与资源管理要求

- 构建产物、Qt Creator 本地配置、缓存文件不提交到仓库。
- 发布签名文件、安装包、测试大日志不提交到公开仓库。
- 第三方参数库通过 Git 子模块管理，不直接把第三方仓库内容复制进主仓库。
- 自定义界面代码优先放在 `src/UI/`，品牌化资源优先放在 `custom/`。
- 平台部署资源集中放在 `deploy/`，避免散落到业务代码目录。

---

## 许可证

本项目基于 QGroundControl，遵循原项目许可证要求。仓库中包含 `LICENSE-GPL` 与 `LICENSE-APACHE`，第三方依赖和资源可能拥有独立许可证，使用、分发和商用前应逐项核对。
