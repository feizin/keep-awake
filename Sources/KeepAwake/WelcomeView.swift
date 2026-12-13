import AppKit
import SwiftUI

struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 84, height: 84)
                    .padding(.top, 26)

                Text("欢迎使用 Keep Awake")
                    .font(.system(size: 27, weight: .bold))
                    .padding(.top, 14)

                Text("让你离开电脑也能用手机继续 Vibe Coding。")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 11) {
                    FeatureRow(systemName: "cursorarrow.rays", text: "通过菜单栏图标，一键开启或停止防睡眠功能")
                    FeatureRow(systemName: "display", text: "仅接通电源时生效，显示器可睡眠或关闭")
                    FeatureRow(systemName: "power", text: "退出Keep Awake后，自动停止后台进程")
                }
                .padding(.top, 22)

                Button("开始使用", action: onStart)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                    .padding(.top, 26)

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 30)

            ConfettiView()
        }
        .frame(width: 440, height: 400)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

private struct FeatureRow: View {
    let systemName: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 18)
            Text(text)
                .font(.system(size: 13))
        }
    }
}
