---
title: "Interpolations"
sidebar_label: "Interpolations"
description: "Spline and Bezier interpolation functions used by the built-in curves."
---

```swift title="Declaration"
public enum Interpolations: Sendable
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
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
    _ p3: CGFloat,
) -> CGFloat
```

Computes a point on a Catmull-Rom spline.

### QuadraticBezier

```swift title="Declaration"
public static func QuadraticBezier(
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
) -> CGFloat
```

Computes a point on a quadratic Bezier curve.

### CubicBezier

```swift title="Declaration"
public static func CubicBezier(
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
    _ p3: CGFloat,
) -> CGFloat
```

Computes a point on a cubic Bezier curve.

Defined in `Sources/ThreeCurves/Core/Interpolations.swift` and module `ThreeCurves`.

