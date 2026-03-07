// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SwiftDrag",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "SwiftDrag",
            targets: ["SwiftDrag"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftDrag"
        ),
        .testTarget(
            name: "SwiftDragTests",
            dependencies: ["SwiftDrag"]
        ),
    ]
)
