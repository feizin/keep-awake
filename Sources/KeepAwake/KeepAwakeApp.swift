import AppKit
import SwiftUI

@main
struct KeepAwakeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var sleepController = SleepController.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(controller: sleepController)
        } label: {
            Image(systemName: sleepController.state.symbolName)
                .accessibilityLabel(sleepController.state.statusText)
        }
        .menuBarExtraStyle(.menu)
    }
}
