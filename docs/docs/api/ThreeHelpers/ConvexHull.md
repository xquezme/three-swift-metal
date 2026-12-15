---
title: "ConvexHull"
sidebar_label: "ConvexHull"
description: "A convex hull builder using an incremental half-edge algorithm."
---

```swift title="Declaration"
public final class ConvexHull
```

A convex hull builder using an incremental half-edge algorithm.

```js
const hull = new ConvexHull().setFromPoints( points );
hull.containsPoint( origin );
```

```swift
let hull = ConvexHull().setFromPoints(points)
hull.containsPoint(origin)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### tolerance

```swift title="Declaration"
public var tolerance: CGFloat = -1
```

### faces

```swift title="Declaration"
public var faces: [Face] = []
```

### newFaces

```swift title="Declaration"
public var newFaces: [Face] = []
```

### assigned

```swift title="Declaration"
public var assigned = VertexList()
```

### unassigned

```swift title="Declaration"
public var unassigned = VertexList()
```

### vertices

```swift title="Declaration"
public var vertices: [VertexNode] = []
```

## Methods

### setFromPoints

```swift title="Declaration"
public func setFromPoints(_ points: [Vector3]) -> ConvexHull
```

Computes the hull from the given points when at least four are given.

### setFromObject

```swift title="Declaration"
public func setFromObject(_ object: Object3D) -> ConvexHull
```

Computes the hull from the visible geometry of an object hierarchy.

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

Returns whether the point lies inside or on the hull boundary.

### intersectRay

```swift title="Declaration"
public func intersectRay(_ ray: Ray, _ target: inout Vector3) -> Vector3?
```

Intersects a ray with the convex hull and writes the hit point when present.

### intersectsRay

```swift title="Declaration"
public func intersectsRay(_ ray: Ray) -> Bool
```

Returns whether a ray intersects the convex hull.

### makeEmpty

```swift title="Declaration"
public func makeEmpty() -> ConvexHull
```

Clears the faces and vertices.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexHull.swift` and module `ThreeHelpers`.

