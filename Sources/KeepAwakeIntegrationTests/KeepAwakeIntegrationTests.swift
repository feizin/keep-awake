import Foundation
import KeepAwakeCore

@main
struct KeepAwakeIntegrationTests {
    @MainActor
    static func main() async throws {
        let service = CaffeinateService()

        try service.start { requested, _ in
            if !requested {
                fatalError("Unexpected caffeinate termination")
            }
        }

        try require(service.isRunning, "caffeinate did not start")
        let enabledAssertionValue = try preventSystemSleepValue()
        try require(enabledAssertionValue == 1, "PreventSystemSleep was not enabled")

        if CommandLine.arguments.contains("--exit-without-stop") {
            print("PASS: assertion enabled; exiting without stop")
            return
        }

        service.stop()

        for _ in 0..<60 where service.isRunning {
            try await Task.sleep(nanoseconds: 50_000_000)
        }

        try require(!service.isRunning, "caffeinate did not stop")
        let releasedAssertionValue = try preventSystemSleepValue()
        try require(releasedAssertionValue == 0, "PreventSystemSleep was not released")
        print("PASS: start/stop creates and releases PreventSystemSleep")
    }

    @MainActor
    private static func preventSystemSleepValue() throws -> Int? {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        process.arguments = ["-g", "assertions"]
        process.standardOutput = output
        try process.run()
        process.waitUntilExit()

        let data = output.fileHandleForReading.readDataToEndOfFile()
        let text = String(decoding: data, as: UTF8.self)

        for line in text.split(separator: "\n") {
            let fields = line.split(separator: " ")
            if fields.first == "PreventSystemSleep", fields.count == 2 {
                return Int(fields[1])
            }
        }

        return nil
    }

    private static func require(_ condition: @autoclosure () -> Bool, _ message: String) throws {
        if !condition() {
            throw IntegrationTestError.failed(message)
        }
    }
}

enum IntegrationTestError: Error {
    case failed(String)
}
