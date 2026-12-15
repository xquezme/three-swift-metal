---
title: "GeometryUtils"
sidebar_label: "GeometryUtils"
description: "Procedural space-filling curve helpers."
---

```swift title="Declaration"
public enum GeometryUtils: Sendable
```

Procedural space-filling curve helpers.

```js
const points = GeometryUtils.hilbert2D();
```

```swift
let points = GeometryUtils.hilbert2D()
```

## Methods

### hilbert2D

```swift title="Declaration"
public static func hilbert2D(
    center: Vector3 = Vector3(0, 0, 0),
    size: CGFloat = 10,
    iterations: Int = 1,
    v0: Int = 0,
    v1: Int = 1,
    v2: Int = 2,
    v3: Int = 3,
) -> [Vector3]
```

Generates points on a 2D Hilbert curve in the XZ plane.

### hilbert3D

```swift title="Declaration"
public static func hilbert3D(
    center: Vector3 = Vector3(0, 0, 0),
    size: CGFloat = 10,
    iterations: Int = 1,
    v0: Int = 0,
    v1: Int = 1,
    v2: Int = 2,
    v3: Int = 3,
    v4: Int = 4,
    v5: Int = 5,
    v6: Int = 6,
    v7: Int = 7,
) -> [Vector3]
```

Generates points on a 3D Hilbert curve.

### gosper

```swift title="Declaration"
public static func gosper(size: CGFloat = 1) -> [CGFloat]
```

Generates Gosper island points in the XY plane as flat `x, y, z` values.

Defined in `Sources/ThreeGeometries/Core/GeometryUtils.swift` and module `ThreeGeometries`.

