---
title: "ConvexGeometry"
sidebar_label: "ConvexGeometry"
description: "Generates a convex hull mesh from a set of points."
---

```swift title="Declaration"
public final class ConvexGeometry: BufferGeometry
```

Generates a convex hull mesh from a set of points.

```js
const geometry = new ConvexGeometry( points );
```

```swift
let geometry = ConvexGeometry(points)
```

## Initializers

### init

```swift title="Declaration"
public required override init()
```

### init (2)

```swift title="Declaration"
public init(_ points: [Vector3])
```

Creates a convex hull geometry from points.

## Methods

### setFromPoints

```swift title="Declaration"
public override func setFromPoints(_ points: [Vector3]) -> Self
```

Rebuilds the geometry from the given points.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexGeometry.swift` and module `ThreeHelpers`.

