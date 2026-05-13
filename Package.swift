// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Lens",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "LensCore", targets: ["LensCore"]),
        .library(name: "Lens", targets: ["Lens"])
    ],
    targets: [
        // Pure-logic target: cross-platform, testable on Linux/macOS
        .target(
            name: "LensCore",
            path: "Sources/LensCore"
        ),
        // iOS app layer: SwiftUI, URLSession, UserNotifications
        .target(
            name: "Lens",
            dependencies: ["LensCore"],
            path: "Sources/Lens"
        ),
        .testTarget(
            name: "LensTests",
            dependencies: ["LensCore"],
            path: "Tests/LensTests"
        )
    ]
)
