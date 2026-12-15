---
title: "TileShadowTile"
sidebar_label: "TileShadowTile"
description: "A tile subdivision of a shadow map."
---

```swift title="Declaration"
public struct TileShadowTile: Sendable, Equatable
```

A tile subdivision of a shadow map.

## Properties

### x

```swift title="Declaration"
public var x: [CGFloat]
```

The horizontal range from `0` to `1`.

### y

```swift title="Declaration"
public var y: [CGFloat]
```

The vertical range from `0` to `1`.

### index

```swift title="Declaration"
public var index: Int
```

The tile index from left to right and top to bottom.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

