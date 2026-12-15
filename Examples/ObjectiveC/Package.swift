// swift-tools-version: 6.2
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ThreeSwiftObjCShowcase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "ObjCShowcase", targets: ["ObjCShowcase"])
    ],
    dependencies: [
        .package(path: "../..")
    ],
    targets: [
        .executableTarget(
            name: "ObjCShowcase",
            dependencies: [
                .product(name: "ThreeObjC", package: "three-swift")
            ],
            path: "Sources",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("Metal"),
                .linkedFramework("MetalKit"),
            ],
            swiftSettings: sharedSwiftSettings,
        )
    ],
    swiftLanguageModes: [.v6],
)
