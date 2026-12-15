---
title: Overview
sidebar_label: Overview
description: ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API. Metal is the only renderer. Supports iOS 18+, macOS 15+, SwiftUI, and Objective-C.
sidebar_position: 1
---

ThreeSwift is a Swift package for Apple platforms that migrated the Three.js API. Metal is the only renderer. It has no browser layer or WebGL layer and no runtime dependencies. The public Three.js API is the specification. Class names, properties, defaults, mutability, and behavior follow Three.js. Math uses Float32 simd types. Scene objects use the main actor. iOS 18+ and macOS 15+ are supported targets; tvOS 18+ and visionOS 2+ build.

## Install

Add ThreeSwift to `Package.swift`:

```text
dependencies: [
    .package(url: "https://github.com/xquezme/three-swift.git", from: "0.1.0")
]
```

Import `ThreeSwift` for the full API. Import one module, such as `ThreeMath`, when you need only that module.

## Start

1. Read [Getting Started](guides/getting-started.md).
2. Build the first scene.
3. Use the [Migration Guide](guides/migration-guide.md) for existing Three.js code.
4. Find a public type in the [API Reference](api/index.md).

## Explore

| Topic | Start here |
| --- | --- |
| Add-ons | [Add-ons](addons/index.md): loaders, post-processing, controls, SwiftUI, and Objective-C |
| Modules | [Modules](modules/index.md): targets, dependencies, and scope |
| SwiftUI | [SwiftUI hosting](addons/swiftui.md): host a scene with `MetalView` |
| Objective-C | [Objective-C](addons/objective-c.md): use the `ThreeObjC` facade |
| Architecture | [Architecture](guides/architecture.md): concurrency, renderer, and platform rules |

## API layers

The API has three layers:

1. **Three.js API:** class names and behavior from Three.js. The implementation builds on this layer.
2. **Swift extensions:** labeled overloads, `+=` and `-=` operators, `Codable` math, and simd interop. They do not change the Three.js API.
3. **ThreeDSL:** an optional result-builder product such as `Scene { Group { Mesh(...) } }`. It builds on the Three.js API.