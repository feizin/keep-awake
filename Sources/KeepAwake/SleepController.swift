import Combine
import Foundation
import KeepAwakeCore

enum SleepState: Equatable {
    case stopped
    case starting
    case running
    case stopping
    case failed(String)

    var statusText: String {
        switch self {
        case .stopped: "未开启"
        case .starting: "正在开启"
        case .running: "已开启"
        case .stopping: "正在停止"
        case .failed: "异常"
        }
    }

    var symbolName: String {
        switch self {
        case .stopped: "cup.and.saucer"
        case .starting, .stopping: "clock"
        case .running: "cup.and.saucer.fill"
        case .failed: "exclamationmark.triangle"
        }
    }

}

@MainActor
final class SleepController: ObservableObject {
    static let shared = SleepController()

    @Published private(set) var state: SleepState = .stopped
    @Published private(set) var menuBarOpacity = 0.45

    private let service = CaffeinateService()
    private var iconAnimationTask: Task<Void, Never>?

    private init() {}

    var actionTitle: String {
        switch state {
        case .stopped, .failed: "开启防睡眠"
        case .starting: "正在开启…"
        case .running: "停止防睡眠"
        case .stopping: "正在停止…"
        }
    }

    var canPerformAction: Bool {
        switch state {
        case .stopped, .running, .failed: true
        case .starting, .stopping: false
        }
    }

    var needsQuitConfirmation: Bool {
        switch state {
        case .starting, .running, .stopping: true
        case .stopped, .failed: false
        }
    }

    var errorMessage: String? {
        if case .failed(let message) = state {
            return message
        }
        return nil
    }

    func toggle() {
        switch state {
        case .stopped, .failed:
            start()
        case .running:
            stop()
        case .starting, .stopping:
            break
        }
    }

    func start() {
        switch state {
        case .stopped, .failed:
            break
        default:
            return
        }

        state = .starting
        playIconAnimation([0.45, 0.1, 0.25, 0.55, 0.85, 1], interval: 60_000_000)

        do {
            try service.start { [weak self] requested, terminationStatus in
                self?.handleTermination(requested: requested, terminationStatus: terminationStatus)
            }
            state = .running
        } catch {
            iconAnimationTask?.cancel()
            menuBarOpacity = 1
            state = .failed("无法启动防睡眠进程，请重试。")
        }
    }

    func stop() {
        switch state {
        case .starting, .running:
            state = .stopping
            playIconAnimation([1, 0.65, 0.45], interval: 70_000_000)
            service.stop()
        case .stopped, .stopping, .failed:
            break
        }
    }

    private func playIconAnimation(_ values: [Double], interval: UInt64) {
        iconAnimationTask?.cancel()
        iconAnimationTask = Task { [weak self] in
            guard let self else { return }

            for value in values {
                if Task.isCancelled { return }
                self.menuBarOpacity = value
                try? await Task.sleep(nanoseconds: interval)
            }
        }
    }

    private func handleTermination(requested: Bool, terminationStatus: Int32) {
        if requested {
            state = .stopped
            return
        }

        switch state {
        case .starting, .running:
            iconAnimationTask?.cancel()
            menuBarOpacity = 1
            state = .failed(
                terminationStatus == 0
                    ? "防睡眠进程已结束，请重新开启。"
                    : "防睡眠进程意外退出，请重新开启。"
            )
        case .stopped, .stopping, .failed:
            break
        }
    }
}
