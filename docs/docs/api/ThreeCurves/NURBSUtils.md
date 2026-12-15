---
title: "NURBSUtils"
sidebar_label: "NURBSUtils"
description: "NURBS basis and evaluation utilities."
---

```swift title="Declaration"
public enum NURBSUtils
```

NURBS basis and evaluation utilities.

```js
import * as NURBSUtils from 'three/addons/curves/NURBSUtils.js';
```

```swift
let span = NURBSUtils.findSpan(3, 0.5, knots)
```

## Methods

### findSpan

```swift title="Declaration"
public static func findSpan(_ p: Int, _ u: CGFloat, _ U: [CGFloat]) -> Int
```

Finds the knot span containing `u`.

### calcBasisFunctions

```swift title="Declaration"
public static func calcBasisFunctions(_ span: Int, _ u: CGFloat, _ p: Int, _ U: [CGFloat]) -> [CGFloat]
```

Calculates the `p + 1` nonzero basis functions.

### calcBSplinePoint

```swift title="Declaration"
public static func calcBSplinePoint(_ p: Int, _ U: [CGFloat], _ P: [Vector4], _ u: CGFloat) -> Vector4
```

Evaluates a homogeneous B-spline curve point.

### calcBasisFunctionDerivatives

```swift title="Declaration"
public static func calcBasisFunctionDerivatives(
    _ span: Int,
    _ u: CGFloat,
    _ p: Int,
    _ n: Int,
    _ U: [CGFloat],
) -> [[CGFloat]]
```

Calculates basis function derivatives `[n + 1][p + 1]`.

### calcBSplineDerivatives

```swift title="Declaration"
public static func calcBSplineDerivatives(
    _ p: Int,
    _ U: [CGFloat],
    _ P: [Vector4],
    _ u: CGFloat,
    _ nd: Int,
) -> [Vector4]
```

Calculates homogeneous B-spline curve derivatives.

### calcKoverI

```swift title="Declaration"
public static func calcKoverI(_ k: Int, _ i: Int) -> CGFloat
```

Calculates `k! / (i! (k - i)!)`.

### calcRationalCurveDerivatives

```swift title="Declaration"
public static func calcRationalCurveDerivatives(_ Pders: [Vector4]) -> [Vector3]
```

Calculates rational curve derivatives.

### calcNURBSDerivatives

```swift title="Declaration"
public static func calcNURBSDerivatives(
    _ p: Int,
    _ U: [CGFloat],
    _ P: [Vector4],
    _ u: CGFloat,
    _ nd: Int,
) -> [Vector3]
```

Calculates rational NURBS curve derivatives.

### calcSurfacePoint

```swift title="Declaration"
public static func calcSurfacePoint(
    _ p: Int,
    _ q: Int,
    _ U: [CGFloat],
    _ V: [CGFloat],
    _ P: [[Vector4]],
    _ u: CGFloat,
    _ v: CGFloat,
    _ target: inout Vector3,
)
```

Evaluates a rational B-spline surface point.

### calcVolumePoint

```swift title="Declaration"
public static func calcVolumePoint(
    _ p: Int,
    _ q: Int,
    _ r: Int,
    _ U: [CGFloat],
    _ V: [CGFloat],
    _ W: [CGFloat],
    _ P: [[[Vector4]]],
    _ u: CGFloat,
    _ v: CGFloat,
    _ w: CGFloat,
    _ target: inout Vector3,
)
```

Evaluates a rational B-spline volume point.

Defined in `Sources/ThreeCurves/NURBS/NURBSUtils.swift` and module `ThreeCurves`.

