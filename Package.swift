// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SketchKit",
    platforms: [.iOS("9.0"), .tvOS("9.0"), .macOS("10.11")],
    products: [
        .library(
            name: "SketchKit",
            targets: ["SketchKit"])
    ],
    targets: [
        .target(
            name: "SketchKit",
            path: "Sources"),
        .testTarget(
            name: "SketchKitTests",
            dependencies: ["SketchKit"])
    ],
    swiftLanguageModes: [.v6]
)
