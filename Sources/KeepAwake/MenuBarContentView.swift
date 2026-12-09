import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var controller: SleepController

    var body: some View {
        Text("防睡眠：\(controller.state.statusText)")

        if let errorMessage = controller.errorMessage {
            Text(errorMessage)
        }

        Button(controller.actionTitle) {
            controller.toggle()
        }
        .disabled(!controller.canPerformAction)

        Divider()
        Text("仅接通电源时生效")
        Divider()

        Button("退出 Keep Awake") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
