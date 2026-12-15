---
title: "Face"
sidebar_label: "Face"
description: "A face of a convex hull half-edge structure."
---

```swift title="Declaration"
public final class Face
```

A face of a convex hull half-edge structure.

```js
const face = Face.create( a, b, c );
```

```swift
let face = Face.create(a, b, c)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### normal

```swift title="Declaration"
public var normal = Vector3()
```

### midpoint

```swift title="Declaration"
public var midpoint = Vector3()
```

### area

```swift title="Declaration"
public var area: CGFloat = 0
```

### constant

```swift title="Declaration"
public var constant: CGFloat = 0
```

### outside

```swift title="Declaration"
public var outside: VertexNode?
```

### mark

```swift title="Declaration"
public var mark: Int = 0
```

### edge

```swift title="Declaration"
public var edge: HalfEdge?
```

## Methods

### create

```swift title="Declaration"
public static func create(_ a: VertexNode, _ b: VertexNode, _ c: VertexNode) -> Face
```

Creates a face from three vertex nodes and computes its plane.

### getEdge

```swift title="Declaration"
public func getEdge(_ i: Int) -> HalfEdge?
```

Returns the edge at the given index around the face.

### compute

```swift title="Declaration"
public func compute() -> Face
```

### distanceToPoint

```swift title="Declaration"
public func distanceToPoint(_ point: Vector3) -> CGFloat
```

Returns the signed distance from a point to the face plane.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexHullTypes.swift` and module `ThreeHelpers`.

