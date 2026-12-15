---
title: "NURBSVolume"
sidebar_label: "NURBSVolume"
description: "A NURBS volume with homogeneous control points."
---

```swift title="Declaration"
public final class NURBSVolume
```

A NURBS volume with homogeneous control points.

```js
const volume = new NURBSVolume( degree1, degree2, degree3, knots1, knots2, knots3, controlPoints );
```

```swift
let volume = NURBSVolume(degree1: 2, degree2: 2, degree3: 2, knots1: knots1, knots2: knots2, knots3: knots3, controlPoints: controlPoints)
```

## Initializers

### init

```swift title="Declaration"
public init(
    degree1: Int,
    degree2: Int,
    degree3: Int,
    knots1: [Float],
    knots2: [Float],
    knots3: [Float],
    controlPoints: [[[Vector4]]]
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

### degree3

```swift title="Declaration"
public var degree3: Int
```

### knots1

```swift title="Declaration"
public var knots1: [Float]
```

### knots2

```swift title="Declaration"
public var knots2: [Float]
```

### knots3

```swift title="Declaration"
public var knots3: [Float]
```

### controlPoints

```swift title="Declaration"
public var controlPoints: [[[Vector4]]]
```

## Methods

### getPoint

```swift title="Declaration"
public func getPoint(_ t1: Float, _ t2: Float, _ t3: Float) -> Vector3
```

Evaluates the volume point at `(t1, t2, t3)`.

### getPoint (2)

```swift title="Declaration"
public func getPoint(_ t1: Float, _ t2: Float, _ t3: Float, _ target: inout Vector3)
```

Evaluates the volume point and writes it into `target`.

Defined in `Sources/ThreeCurves/NURBSVolume.swift` and module `ThreeCurves`.

