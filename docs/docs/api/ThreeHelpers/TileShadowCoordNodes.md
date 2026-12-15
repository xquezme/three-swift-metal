---
title: "TileShadowCoordNodes"
sidebar_label: "TileShadowCoordNodes"
description: "Node data for a tiled shadow coordinate lookup."
---

```swift title="Declaration"
public struct TileShadowCoordNodes
```

Node data for a tiled shadow coordinate lookup.

## Properties

### shadowPosition

```swift title="Declaration"
public let shadowPosition: Node
```

The world position in shadow clip space.

### shadowCoord

```swift title="Declaration"
public let shadowCoord: Node
```

The normalized shadow coordinates.

### tile

```swift title="Declaration"
public let tile: Node
```

The selected tile coordinates.

### depthLayer

```swift title="Declaration"
public let depthLayer: Node
```

The depth layer index.

### tileCoord

```swift title="Declaration"
public let tileCoord: Node
```

The tile-local shadow coordinate.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

