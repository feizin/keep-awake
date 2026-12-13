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
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.10.1")
    ],
    targets: [
        .target(
            name: "KeepAwakeCore",
            path: "Sources/KeepAwakeCore"
        ),
        .executableTarget(
            name: "KeepAwake",
            dependencies: [
                "KeepAwakeCore",
                .product(name: "Sparkle", package: "Sparkle")
            ],
            path: "Sources/KeepAwake"
        ),
        .executableTarget(
            name: "KeepAwakeIntegrationTests",
            dependencies: ["KeepAwakeCore"],
            path: "Sources/KeepAwakeIntegrationTests"
        )
    ]
)
