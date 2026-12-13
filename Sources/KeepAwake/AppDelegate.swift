import AppKit
import Sparkle

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, SPUUpdaterDelegate {
    private var statusBarController: StatusBarController?
    private var welcomeWindowController: WelcomeWindowController?
    private var isInstallingUpdate = false
    private lazy var updaterController = SPUStandardUpdaterController(
        startingUpdater: true,
        updaterDelegate: self,
        userDriverDelegate: nil
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusBarController = StatusBarController(updaterController: updaterController)
        showWelcomeIfNeeded()
    }

    private func showWelcomeIfNeeded() {
        let defaults = UserDefaults.standard
        let key = "hasShownWelcome"
        guard !defaults.bool(forKey: key) else { return }

        let controller = WelcomeWindowController { [weak self] in
            defaults.set(true, forKey: key)
            self?.welcomeWindowController = nil
        }
        welcomeWindowController = controller
        controller.showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard !isInstallingUpdate, SleepController.shared.needsQuitConfirmation else {
            return .terminateNow
        }

        NSApp.activate(ignoringOtherApps: true)

        let alert = NSAlert()
        alert.messageText = "退出 Keep Awake？"
        alert.informativeText = "退出后将停止防睡眠。"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "退出")
        alert.addButton(withTitle: "取消")

        return alert.runModal() == .alertFirstButtonReturn ? .terminateNow : .terminateCancel
    }

    func applicationWillTerminate(_ notification: Notification) {
        SleepController.shared.stop()
    }

    func updater(_ updater: SPUUpdater, willInstallUpdate item: SUAppcastItem) {
        isInstallingUpdate = true
        SleepController.shared.stop()
    }

    func updater(_ updater: SPUUpdater, didAbortWithError error: Error) {
        isInstallingUpdate = false
    }
}
