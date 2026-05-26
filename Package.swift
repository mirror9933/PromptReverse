// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PromptReverse",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "PromptReverse",
            path: "Sources"
        ),
        .testTarget(
            name: "PromptReverseTests",
            dependencies: ["PromptReverse"]
        )
    ]
)
