---
title: "NURBSSurface"
sidebar_label: "NURBSSurface"
description: "A NURBS surface with homogeneous control points."
---

```swift title="Declaration"
public final class NURBSSurface
```

A NURBS surface with homogeneous control points.

```js
const surface = new NURBSSurface( degree1, degree2, knots1, knots2, controlPoints );
```

```swift
let surface = NURBSSurface(degree1: 2, degree2: 2, knots1: knots1, knots2: knots2, controlPoints: controlPoints)
```

## Initializers

### init

```swift title="Declaration"
public init(
    degree1: Int,
    degree2: Int,
    knots1: [CGFloat],
    knots2: [CGFloat],
    controlPoints: [[Vector4]],
)
```

## Properties

### degree1

```swift title="Declaration"
public var degree1: Int
```

### degree2

```swift title="Declaration"
public var degree2: Int
```

### knots1

```swift title="Declaration"
public var knots1: [CGFloat]
```

### knots2

```swift title="Declaration"
public var knots2: [CGFloat]
```

### controlPoints

```swift title="Declaration"
public var controlPoints: [[Vector4]]
```

## Methods

### getPoint

```swift title="Declaration"
public func getPoint(_ t1: CGFloat, _ t2: CGFloat) -> Vector3
```

Evaluates the surface point at `(t1, t2)`.

### getPoint (2)

```swift title="Declaration"
public func getPoint(_ t1: CGFloat, _ t2: CGFloat, _ target: inout Vector3)
```

Evaluates the surface point and writes it into `target`.

Defined in `Sources/ThreeCurves/NURBS/NURBSSurface.swift` and module `ThreeCurves`.

