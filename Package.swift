// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KeepAwake",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "KeepAwake", targets: ["KeepAwake"])
    ],
    targets: [
        .target(
            name: "KeepAwakeCore",
            path: "Sources/KeepAwakeCore"
        ),
        .executableTarget(
            name: "KeepAwake",
            dependencies: ["KeepAwakeCore"],
            path: "Sources/KeepAwake"
        ),
        .executableTarget(
            name: "KeepAwakeIntegrationTests",
            dependencies: ["KeepAwakeCore"],
            path: "Sources/KeepAwakeIntegrationTests"
        )
    ]
)
