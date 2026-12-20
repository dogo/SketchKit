// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SketchKit",
    platforms: [.iOS(.v15), .tvOS(.v15), .macOS(.v12)],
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
