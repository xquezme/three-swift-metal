// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftShowcase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "Showcase", targets: ["Showcase"])
    ],
    dependencies: [
        .package(path: "../..")
    ],
    targets: [
        .executableTarget(
            name: "Showcase",
            dependencies: [
                .product(name: "ThreeSwift", package: "three-swift"),
                .product(name: "ThreeSnapshotTesting", package: "three-swift"),
            ],
            swiftSettings: sharedSwiftSettings,
        )
    ],
    swiftLanguageModes: [.v6],
)
