// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Pivot",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "Pivot", path: "Sources/Pivot"),
        .testTarget(name: "PivotTests", dependencies: ["Pivot"], path: "Tests/PivotTests"),
    ]
)
