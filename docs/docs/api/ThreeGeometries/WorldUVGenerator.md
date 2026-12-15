---
title: "WorldUVGenerator"
sidebar_label: "WorldUVGenerator"
description: "The default UV generator for ExtrudeGeometry."
---

```swift title="Declaration"
public struct WorldUVGenerator: ExtrudeGeometry.UVGenerator, Sendable
```

The default UV generator for `ExtrudeGeometry`.

Top faces use the shape plane coordinates directly. Side walls use the
horizontal coordinate along the outline and the extrusion depth.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### generateTopUV

```swift title="Declaration"
public func generateTopUV(
    _ geometry: BufferGeometry,
    _ vertices: [CGFloat],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
) -> [Vector2]
```

### generateSideWallUV

```swift title="Declaration"
public func generateSideWallUV(
    _ geometry: BufferGeometry,
    _ vertices: [CGFloat],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
    _ indexD: Int,
) -> [Vector2]
```

Defined in `Sources/ThreeGeometries/Extrude/ExtrudeGeometry.swift` and module `ThreeGeometries`.

