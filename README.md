<p align="center">
  <img src="./assets/readme/hero.svg" width="100%" alt="Keep Awake：macOS 菜单栏一键防睡眠工具，长任务不中断，手机随时远程 Vibe Coding；基于系统 caffeinate，原生 Swift 实现">
</p>

Keep Awake 是一款轻量、原生的 macOS 菜单栏工具：点一下开启防睡眠，再点一下停止。下载、构建、备份等长任务安心跑完；出门在外，用手机随时远程连回 Mac 做 Vibe Coding，也不怕它中途睡着、会话断开。底层只调用系统自带的 `caffeinate`，不需要管理员权限或第三方运行时；仅检查更新时需要网络。

## 状态一眼可辨

<p align="center">
  <img src="./assets/readme/states.svg" width="100%" alt="菜单栏图标两种状态：关闭 45% 半透明、开启 100% 全亮，切换时淡出淡入">
</p>

菜单栏图标用透明度说话：关闭时半透明（45%），Mac 可正常睡眠；开启时全亮（100%），系统保持唤醒。切换时播放一次短暂的淡出淡入，点击图标即可开启或停止，不用猜当前是否在防睡眠。

## 为什么放心用

- 只停止 Keep Awake 自己创建的 `caffeinate` 子进程，不使用 `killall` / `pkill`，不影响其他程序。
- `caffeinate -w` 绑定应用生命周期：应用退出（含异常退出）后断言自动释放，不留后台进程。
- 防睡眠开启期间退出应用需要二次确认，避免误关。
- 不申请完全磁盘访问、辅助功能等无关权限；核心防睡眠功能不依赖网络，仅检查更新时访问更新源。

## 工作原理

<p align="center">
  <img src="./assets/readme/lifecycle.svg" width="100%" alt="Keep Awake 启动 caffeinate -s -w 子进程创建 PreventSystemSleep 断言；停止只终止自己的子进程，退出时断言自动释放">
</p>

```text
/usr/bin/caffeinate -s -w <Keep Awake PID>
```

- `-s`：创建系统防睡眠断言（仅接通电源时保证生效）。
- `-w`：`caffeinate` 随 Keep Awake 进程结束而退出，降低异常退出后遗留后台进程的风险。

菜单栏由 AppKit `NSStatusItem` 直接驱动，模板图标与透明度动画均为原生实现。

## 快速开始

环境要求：Apple Silicon（`arm64`）MacBook · macOS 13.0+ · Swift 5.9+ 工具链。完整 Xcode 或仅命令行工具链均可构建，使用 Xcode 时可直接打开 `Package.swift`。

```bash
git clone https://github.com/feizin/keep-awake.git
cd keep-awake
./Scripts/package-app.sh
open "Build/Keep Awake.app"
```

打包脚本以 Release 配置构建 arm64 可执行文件、生成应用图标，并输出完整应用到 `Build/Keep Awake.app`。

## 使用方法

1. 点击菜单栏中的 Keep Awake 图标，选择「开启防睡眠」。
2. 菜单显示「已开启」后，开始执行长时间任务。
3. 任务完成后，选择「停止防睡眠」。
4. 防睡眠开启期间退出应用，会先弹出确认。

## 使用限制

- **仅在接通电源时生效**：底层使用 `caffeinate -s`，该参数不保证电池供电时阻止系统睡眠。
- 允许显示器进入睡眠，不等于屏幕常亮。
- 不承诺 MacBook 合盖后继续保持唤醒。
- 用户手动睡眠、关机或重启不属于防睡眠失败。
- 当前仅面向 Apple Silicon 芯片的 MacBook Air 和 MacBook Pro。

## 集成测试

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

测试会操作系统电源断言，建议在接通电源且没有其他程序占用 `PreventSystemSleep` 断言时运行。结束后可复查：

```bash
pmset -g assertions
pgrep -fl caffeinate
```

<details>
<summary>项目结构</summary>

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

</details>

<details>
<summary>分发说明</summary>

当前打包脚本使用本地 ad hoc 签名，适合本机开发和测试，并会生成嵌入 Sparkle 的 App 与 ZIP。应用通过 Sparkle 检查更新，发布时需要将签名 ZIP 上传到 GitHub Releases，并将 `appcast.xml` 部署到 `https://keepawake.feizin.top/appcast.xml`。

正式对外分发前还需要：

- 保持 Bundle Identifier 稳定，使用 Developer ID 证书签名。
- 完成 Apple 公证。
- 妥善备份 Sparkle EdDSA 私钥，不要将私钥提交仓库。
- 按需要制作 DMG 或其他安装包。

第三方菜单栏图标的授权与署名要求应在公开发布前另行确认。

</details>