// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftGallery",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "Gallery", targets: ["Gallery"]),
        .library(name: "GalleryCore", targets: ["GalleryCore"]),
    ],
    dependencies: [
        .package(path: "../..")
    ],
    targets: [
        .target(
            name: "GalleryCore",
            dependencies: [
                .product(name: "ThreeSwift", package: "three-swift")
            ],
            resources: [.copy("Assets")],
            swiftSettings: sharedSwiftSettings,
        ),
        .executableTarget(
            name: "Gallery",
            dependencies: ["GalleryCore"],
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "GallerySnapshotTests",
            dependencies: [
                "GalleryCore",
                .product(name: "ThreeSnapshotTesting", package: "three-swift"),
            ],
            swiftSettings: sharedSwiftSettings,
        ),
    ],
    swiftLanguageModes: [.v6],
)
