---
title: "TileShadowNodeOptions"
sidebar_label: "TileShadowNodeOptions"
description: "Construction options for TileShadowNode."
---

```swift title="Declaration"
public struct TileShadowNodeOptions: Sendable, Equatable
```

Construction options for `TileShadowNode`.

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
public var resolution: Vector2?
```

The resolution of one tile. Defaults to the light shadow map size.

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

