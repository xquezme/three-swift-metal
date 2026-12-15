---
title: "Interpolations"
sidebar_label: "Interpolations"
description: "Spline and Bezier interpolation functions used by the built-in curves."
---

```swift title="Declaration"
public enum Interpolations
```

Spline and Bezier interpolation functions used by the built-in curves.

```js
const value = THREE.CubicBezier( 0.5, 0, 1, 2, 3 );
```

```swift
let value = Interpolations.CubicBezier(0.5, 0, 1, 2, 3)
```

## Methods

### CatmullRom

```swift title="Declaration"
public static func CatmullRom(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float,
    _ p3: Float
) -> Float
```

Computes a point on a Catmull-Rom spline.

### QuadraticBezier

```swift title="Declaration"
public static func QuadraticBezier(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float
) -> Float
```

Computes a point on a quadratic Bezier curve.

### CubicBezier

```swift title="Declaration"
public static func CubicBezier(
    _ t: Float,
    _ p0: Float,
    _ p1: Float,
    _ p2: Float,
    _ p3: Float
) -> Float
```

Computes a point on a cubic Bezier curve.

Defined in `Sources/ThreeCurves/Interpolations.swift` and module `ThreeCurves`.

