import AppKit
import Combine
import IOKit.ps
import Sparkle

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    private let controller = SleepController.shared
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let statusMenuItem = NSMenuItem()
    private let errorMenuItem = NSMenuItem()
    private let toggleMenuItem = NSMenuItem()
    private let powerSourceItem = NSMenuItem(title: "仅接通电源时生效", action: nil, keyEquivalent: "")
    private let updaterController: SPUStandardUpdaterController
    private var cancellables = Set<AnyCancellable>()

    private lazy var customImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "MenuBarIcon", withExtension: "png"),
              let image = NSImage(contentsOf: url) else {
            return nil
        }
        image.size = NSSize(width: 18, height: 18)
        image.isTemplate = true
        return image
    }()

    init(updaterController: SPUStandardUpdaterController) {
        self.updaterController = updaterController
        super.init()
        setupMenu()
        observeController()
        updateMenu()
    }

    private func setupMenu() {
        statusMenuItem.isEnabled = false
        errorMenuItem.isEnabled = false

        toggleMenuItem.target = self
        toggleMenuItem.action = #selector(toggleSleep)

        powerSourceItem.isEnabled = false
        powerSourceItem.image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "供电状态")

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"

        let updateItem = NSMenuItem(
            title: "检查更新…",
            action: #selector(SPUStandardUpdaterController.checkForUpdates(_:)),
            keyEquivalent: ""
        )
        updateItem.target = updaterController
        updateItem.image = NSImage(systemSymbolName: "arrow.triangle.2.circlepath", accessibilityDescription: "检查更新")

        let websiteItem = NSMenuItem(title: "官方网站", action: #selector(openWebsite), keyEquivalent: "")
        websiteItem.target = self
        websiteItem.image = NSImage(systemSymbolName: "globe", accessibilityDescription: "官方网站")

        let quitItem = NSMenuItem(title: "退出 Keep Awake \(version)", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        quitItem.image = NSImage(systemSymbolName: "power", accessibilityDescription: "退出")

        menu.delegate = self
        menu.addItem(statusMenuItem)
        menu.addItem(errorMenuItem)
        menu.addItem(toggleMenuItem)
        menu.addItem(.separator())
        menu.addItem(powerSourceItem)
        menu.addItem(updateItem)
        menu.addItem(websiteItem)
        menu.addItem(.separator())
        menu.addItem(quitItem)
        statusItem.menu = menu
    }

    private func observeController() {
        controller.$state.sink { [weak self] _ in
            Task { @MainActor in
                self?.updateMenu()
            }
        }
        .store(in: &cancellables)

        controller.$menuBarOpacity.sink { [weak self] opacity in
            Task { @MainActor in
                self?.statusItem.button?.alphaValue = opacity
            }
        }
        .store(in: &cancellables)
    }

    private func updateMenu() {
        statusMenuItem.title = "防睡眠：\(controller.state.statusText)"
        errorMenuItem.title = controller.errorMessage ?? ""
        errorMenuItem.isHidden = controller.errorMessage == nil
        toggleMenuItem.title = controller.actionTitle
        toggleMenuItem.isEnabled = controller.canPerformAction

        let toggleSymbol: String
        switch controller.state {
        case .running, .stopping:
            toggleSymbol = "stop.fill"
        case .stopped, .starting, .failed:
            toggleSymbol = "play.fill"
        }
        toggleMenuItem.image = NSImage(systemSymbolName: toggleSymbol, accessibilityDescription: controller.actionTitle)

        guard let button = statusItem.button else { return }
        button.alphaValue = controller.menuBarOpacity
        button.toolTip = "Keep Awake：\(controller.state.statusText)"
        button.setAccessibilityLabel("Keep Awake：\(controller.state.statusText)")

        if case .failed = controller.state {
            button.image = NSImage(systemSymbolName: "exclamationmark.triangle", accessibilityDescription: "异常")
        } else {
            button.image = customImage ?? NSImage(
                systemSymbolName: controller.state.symbolName,
                accessibilityDescription: controller.state.statusText
            )
        }
    }

    private func updatePowerSourceHint() {
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sourceReference = IOPSGetProvidingPowerSourceType(snapshot)?.takeUnretainedValue() else {
            return
        }

        let source = sourceReference as String
        if source == "Battery Power" {
            powerSourceItem.title = "当前使用电池，防睡眠不保证生效"
            powerSourceItem.image = NSImage(systemSymbolName: "exclamationmark.circle", accessibilityDescription: "电池提示")
        } else {
            powerSourceItem.title = "仅接通电源时生效"
            powerSourceItem.image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "供电状态")
        }
    }

    @objc func menuWillOpen(_ menu: NSMenu) {
        updatePowerSourceHint()
    }

    @objc private func toggleSleep() {
        controller.toggle()
    }

    @objc private func openWebsite() {
        NSWorkspace.shared.open(URL(string: "https://keepawake.feizin.top/")!)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
