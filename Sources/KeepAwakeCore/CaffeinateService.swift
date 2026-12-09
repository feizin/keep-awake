import Foundation

@MainActor
public final class CaffeinateService {
    public typealias TerminationHandler = @MainActor @Sendable (Bool, Int32) -> Void

    private var process: Process?
    private var terminationRequested = false
    private var onTermination: TerminationHandler?

    public var isRunning: Bool {
        process?.isRunning ?? false
    }

    public init() {}

    public func start(onTermination: @escaping TerminationHandler) throws {
        guard process == nil else { return }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        task.arguments = ["-s", "-w", String(getpid())]

        self.terminationRequested = false
        self.onTermination = onTermination

        task.terminationHandler = { [weak self] terminatedProcess in
            let terminationStatus = terminatedProcess.terminationStatus
            Task { @MainActor in
                self?.processDidTerminate(terminationStatus: terminationStatus)
            }
        }

        do {
            try task.run()
            process = task
        } catch {
            self.onTermination = nil
            throw error
        }
    }

    public func stop() {
        guard let process else { return }

        terminationRequested = true
        if process.isRunning {
            process.terminate()
        }
    }

    private func processDidTerminate(terminationStatus: Int32) {
        process = nil

        let requested = terminationRequested
        let handler = onTermination
        onTermination = nil
        handler?(requested, terminationStatus)
    }
}
