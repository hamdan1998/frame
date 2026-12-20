// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Frame",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Frame", targets: ["Frame"])
    ],
    targets: [
        .executableTarget(
            name: "Frame",
            path: "Sources/Frame",
            swiftSettings: [
                .enableUpcomingFeature("StrictConcurrency")
            ]
        ),
        .testTarget(
            name: "FrameTests",
            dependencies: ["Frame"],
            path: "Tests/FrameTests"
        )
    ]
)
