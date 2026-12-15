---
title: "TileShadowEntry"
sidebar_label: "TileShadowEntry"
description: "A tile light, shadow and camera entry."
---

```swift title="Declaration"
public final class TileShadowEntry
```

A tile light, shadow and camera entry.

## Initializers

### init

```swift title="Declaration"
public init(
    light: DirectionalLight,
    shadow: LightShadow,
    camera: Camera,
    depthLayer: Int,
    shadowNode: Node? = nil,
)
```

Creates a tile shadow entry.

## Properties

### light

```swift title="Declaration"
public let light: DirectionalLight
```

The tile light.

### shadow

```swift title="Declaration"
public let shadow: LightShadow
```

The tile shadow configuration.

### camera

```swift title="Declaration"
public let camera: Camera
```

The tile shadow camera.

### depthLayer

```swift title="Declaration"
public let depthLayer: Int
```

The depth texture layer index.

### shadowNode

```swift title="Declaration"
public var shadowNode: Node?
```

An optional node for this tile.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

