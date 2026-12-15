---
title: "LWOLoadResult"
sidebar_label: "LWOLoadResult"
description: "The meshes and materials produced by LWOLoader."
---

```swift title="Declaration"
public struct LWOLoadResult: Sendable
```

The meshes and materials produced by `LWOLoader`.

## Properties

### meshes

```swift title="Declaration"
public var meshes: [Object3D]
```

The top-level meshes of the parsed model.

### materials

```swift title="Declaration"
public var materials: [Material]
```

The parsed materials.

Defined in `Sources/ThreeLoaders/Models/LWOLoader.swift` and module `ThreeLoaders`.

