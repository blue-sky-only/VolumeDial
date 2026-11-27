// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "VolumeDial",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "VolumeDial", targets: ["VolumeDial"])
    ],
    targets: [
        .target(name: "VolumeDialCore"),
        .executableTarget(
            name: "VolumeDial",
            dependencies: ["VolumeDialCore"]
        ),
        .testTarget(
            name: "VolumeDialCoreTests",
            dependencies: ["VolumeDialCore"]
        )
    ]
)
