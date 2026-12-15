---
title: "MeshletHZBLevel"
sidebar_label: "MeshletHZBLevel"
description: "One level of the hierarchical depth buffer."
---

```swift title="Declaration"
public struct MeshletHZBLevel: Sendable, Equatable
```

One level of the hierarchical depth buffer.

## Properties

### offset

```swift title="Declaration"
public var offset: Int
```

The offset of the level in the HZB storage buffer.

### width

```swift title="Declaration"
public var width: Int
```

The width of the level in texels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the level in texels.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

