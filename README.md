# Keep Awake

![Keep Awake 图标](Resources/KeepAwake.iconset/icon_128x128.png)

Keep Awake 是一款轻量、原生的 macOS 菜单栏工具，通过系统自带的 `caffeinate` 一键开启或停止防睡眠，适合下载、构建、备份和其他长时间任务。

当前版本：`0.1.0`

## 功能特性

- 菜单栏一键开启、停止防睡眠。
- 显示未开启、开启中、已开启、停止中和异常状态。
- 自定义单色菜单栏图标，开启时带有一次性淡出、淡入效果。
- 运行期间退出应用需要确认。
- 只停止由 Keep Awake 创建的 `caffeinate` 进程，不影响其他程序。
- 应用退出后自动释放防睡眠断言，并处理父进程直接退出时的清理。
- 无需管理员权限、网络服务或第三方运行时。

## 使用限制

- **仅在接通电源时生效**：底层使用 `caffeinate -s`，该参数不保证电池供电时阻止系统睡眠。
- 允许显示器进入睡眠，不等于屏幕常亮。
- 不承诺 MacBook 合盖后继续保持唤醒。
- 用户手动睡眠、关机或重启不属于防睡眠失败。
- 当前仅面向 Apple Silicon 芯片的 MacBook Air 和 MacBook Pro。

## 环境要求

- Apple Silicon MacBook，处理器架构为 `arm64`。
- macOS 13.0 或更高版本。
- Swift 5.9 或更高版本的工具链。
- macOS 自带的 `caffeinate`、`iconutil` 和 `codesign`。

可以使用完整 Xcode，也可以仅使用 Swift 命令行工具链完成构建。使用 Xcode 时可直接打开 `Package.swift`。

## 构建与运行

克隆仓库并进入项目目录：

```bash
git clone https://github.com/feizin/keep-awake.git
cd keep-awake
```

执行打包脚本：

```bash
./Scripts/package-app.sh
```

启动应用：

```bash
open "Build/Keep Awake.app"
```

脚本会以 Release 配置构建 arm64 可执行文件，生成应用图标，并将完整应用输出到：

```text
Build/Keep Awake.app
```

## 使用方法

1. 点击菜单栏中的 Keep Awake 图标。
2. 选择“开启防睡眠”。
3. 菜单文字变为“已开启”后，开始执行长时间任务。
4. 任务完成后，选择“停止防睡眠”。
5. 防睡眠开启时退出应用，需要确认退出操作。

菜单栏图标以透明度区分状态：未开启时为半透明，开启后恢复全亮，并在切换时显示一次短暂的淡出、淡入效果。

## 集成测试

正常启停测试：

```bash
swift run KeepAwakeIntegrationTests
```

测试会创建并释放真实的系统防睡眠断言，成功时输出：

```text
PASS: start/stop creates and releases PreventSystemSleep
```

父进程未执行停止直接退出的清理测试：

```bash
swift run KeepAwakeIntegrationTests --exit-without-stop
```

测试会操作系统电源断言，建议在接通电源且没有其他程序占用 `PreventSystemSleep` 断言时运行。测试结束后可通过以下命令检查：

```bash
pmset -g assertions
pgrep -fl caffeinate
```

## 项目结构

```text
keep-awake/
├── Package.swift
├── Sources/
│   ├── KeepAwake/                 # App 入口、生命周期、菜单栏与状态控制
│   ├── KeepAwakeCore/             # caffeinate 进程管理
│   └── KeepAwakeIntegrationTests/ # 独立集成测试入口
├── Resources/
│   ├── KeepAwake.icns             # 打包使用的应用图标
│   ├── KeepAwake.iconset/         # 完整应用图标集
│   ├── MenuBarIcon.svg            # 菜单栏图标矢量源文件
│   └── MenuBarIcon.png            # 菜单栏模板图片
├── Scripts/
│   └── package-app.sh             # arm64 Release 构建与 App 打包
└── SupportFiles/
    └── KeepAwake-Info.plist       # Bundle 配置
```

## 实现说明

应用通过固定路径和参数启动系统程序：

```text
/usr/bin/caffeinate -s -w <Keep Awake PID>
```

其中：

- `-s` 创建系统防睡眠断言。
- `-w` 将 `caffeinate` 的生命周期与 Keep Awake 进程关联，降低应用异常退出后遗留后台进程的风险。
- 停止时只终止应用保存的子进程，不使用 `killall caffeinate` 或 `pkill caffeinate`。
- 菜单栏使用 AppKit `NSStatusItem`，直接控制菜单、模板图标和透明度动画。

应用默认不申请完全磁盘访问、辅助功能或其他无关权限，也不依赖网络连接。

## 分发说明

当前打包脚本使用本地 ad hoc 签名，适合本机开发和测试。正式对外分发前还需要：

- 配置唯一的正式 Bundle Identifier。
- 使用 Developer ID 证书签名。
- 完成 Apple 公证。
- 按需要制作 DMG 或其他安装包。

第三方菜单栏图标的授权与署名要求应在公开发布前另行确认。
