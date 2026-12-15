---
title: "CurvePoint"
sidebar_label: "CurvePoint"
description: "A point type returned by a curve."
---

```swift title="Declaration"
public protocol CurvePoint: Sendable, Equatable
```

A point type returned by a curve.

`Vector2` and `Vector3` conform to this protocol. It keeps `Curve` generic
over its point dimension while sharing the API of 2D and 3D curves.

## Initializers

### init

```swift title="Declaration"
init()
```

Creates a zero point.

## Methods

### equals

```swift title="Declaration"
func equals(_ v: Self) -> Bool
```

Returns `true` if this point has exactly the same components as `v`.

### distanceTo

```swift title="Declaration"
func distanceTo(_ v: Self) -> CGFloat
```

Returns the Euclidean distance to `v`.

### sub

```swift title="Declaration"
mutating func sub(_ v: Self) -> Self
```

Subtracts `v` from this point.

### normalize

```swift title="Declaration"
mutating func normalize() -> Self
```

Normalizes this point to unit length.

Defined in `Sources/ThreeCurves/Core/CurvePoint.swift` and module `ThreeCurves`.

