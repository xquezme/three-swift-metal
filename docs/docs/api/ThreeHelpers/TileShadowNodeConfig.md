---
title: "TileShadowNodeConfig"
sidebar_label: "TileShadowNodeConfig"
description: "Configuration options for TileShadowNode."
---

```swift title="Declaration"
public struct TileShadowNodeConfig: Sendable, Equatable
```

Configuration options for `TileShadowNode`.

## Initializers

### init

```swift title="Declaration"
public init(
    tilesX: Int = 2,
    tilesY: Int = 2,
    resolution: Vector2 = Vector2(512, 512),
    depthType: TextureDataType = UnsignedIntType,
    debug: Bool = false,
)
```

Creates a tiled shadow configuration.

## Properties

### tilesX

```swift title="Declaration"
public var tilesX: Int
```

The number of tiles along the X axis.

### tilesY

```swift title="Declaration"
public var tilesY: Int
```

The number of tiles along the Y axis.

### resolution

```swift title="Declaration"
public var resolution: Vector2
```

The resolution of one tile.

### depthType

```swift title="Declaration"
public var depthType: TextureDataType
```

The depth texture data type.

### debug

```swift title="Declaration"
public var debug: Bool
```

Whether debug mode is enabled.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

