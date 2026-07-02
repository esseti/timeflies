// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TimeFlies",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "TimeFlies",
            path: "Sources/TimeFlies"
        )
    ]
)
