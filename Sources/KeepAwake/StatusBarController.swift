import AppKit
import Combine

@MainActor
final class StatusBarController: NSObject {
    private let controller = SleepController.shared
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let statusMenuItem = NSMenuItem()
    private let errorMenuItem = NSMenuItem()
    private let toggleMenuItem = NSMenuItem()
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

    override init() {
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

        let powerSourceItem = NSMenuItem(title: "仅接通电源时生效", action: nil, keyEquivalent: "")
        powerSourceItem.isEnabled = false

        let quitItem = NSMenuItem(title: "退出 Keep Awake", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self

        menu.addItem(statusMenuItem)
        menu.addItem(errorMenuItem)
        menu.addItem(toggleMenuItem)
        menu.addItem(.separator())
        menu.addItem(powerSourceItem)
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

    @objc private func toggleSleep() {
        controller.toggle()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
