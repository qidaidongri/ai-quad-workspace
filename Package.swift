// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AIQuadWorkspace",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "AIQuadWorkspace", targets: ["AIQuadWorkspace"]),
        .library(name: "AIQuadCore", targets: ["AIQuadCore"])
    ],
    targets: [
        .target(
            name: "AIQuadCore",
            path: "Sources/AIQuadCore"
        ),
        .executableTarget(
            name: "AIQuadWorkspace",
            dependencies: ["AIQuadCore"],
            path: "Sources/AIQuadWorkspace"
        ),
        .testTarget(
            name: "AIQuadCoreTests",
            dependencies: ["AIQuadCore"],
            path: "Tests/AIQuadCoreTests"
        )
    ]
)
