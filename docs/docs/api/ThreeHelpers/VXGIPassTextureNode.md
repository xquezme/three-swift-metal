---
title: "VXGIPassTextureNode"
sidebar_label: "VXGIPassTextureNode"
description: "A pass texture node that samples the CPU voxel GI result."
---

```swift title="Declaration"
public final class VXGIPassTextureNode: Node
```

A pass texture node that samples the CPU voxel GI result.

## Initializers

### init

```swift title="Declaration"
public init(node: VXGINode, isAO: Bool)
```

## Properties

### node

```swift title="Declaration"
public let node: VXGINode
```

The source voxel GI node.

### isAO

```swift title="Declaration"
public let isAO: Bool
```

Whether this node exposes ambient occlusion instead of GI.

### texture

```swift title="Declaration"
public var texture: Texture?
```

An optional texture for downstream sampling.

## Methods

### evaluate

```swift title="Declaration"
public func evaluate(
    _ position: Vector3,
    _ normal: Vector3,
    sample: CGFloat = 0,
    screenCoordinate: Vector2? = nil,
) -> CGFloat
```

Evaluates the represented AO or GI value at a surface point.

### evaluateSample

```swift title="Declaration"
public func evaluateSample(
    _ position: Vector3,
    _ normal: Vector3,
    sample: CGFloat = 0,
    screenCoordinate: Vector2? = nil,
) -> VXGISample
```

Evaluates the represented sample at a surface point.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

