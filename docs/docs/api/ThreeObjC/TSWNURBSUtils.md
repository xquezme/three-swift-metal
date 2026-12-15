---
title: "TSWNURBSUtils"
sidebar_label: "TSWNURBSUtils"
description: "Public class TSWNURBSUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNURBSUtils: NSObject
```

## Methods

### findSpan

```swift title="Declaration"
public static func findSpan(_ p: Int, _ u: CGFloat, _ U: [CGFloat]) -> Int
```

### calcBasisFunctions

```swift title="Declaration"
public static func calcBasisFunctions(_ span: Int, _ u: CGFloat, _ p: Int, _ U: [CGFloat]) -> [CGFloat]
```

### calcBSplinePoint

```swift title="Declaration"
public static func calcBSplinePoint(
    _ p: Int,
    _ U: [CGFloat],
    _ P: [TSWVector4],
    _ u: CGFloat,
) -> TSWVector4
```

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

### calcBSplineDerivatives

```swift title="Declaration"
public static func calcBSplineDerivatives(
    _ p: Int,
    _ U: [CGFloat],
    _ P: [TSWVector4],
    _ u: CGFloat,
    _ nd: Int,
) -> [TSWVector4]
```

### calcKoverI

```swift title="Declaration"
public static func calcKoverI(_ k: Int, _ i: Int) -> CGFloat
```

### calcRationalCurveDerivatives

```swift title="Declaration"
public static func calcRationalCurveDerivatives(_ Pders: [TSWVector4]) -> [TSWVector3]
```

### calcNURBSDerivatives

```swift title="Declaration"
public static func calcNURBSDerivatives(
    _ p: Int,
    _ U: [CGFloat],
    _ P: [TSWVector4],
    _ u: CGFloat,
    _ nd: Int,
) -> [TSWVector3]
```

### calcSurfacePoint

```swift title="Declaration"
public static func calcSurfacePoint(
    _ p: Int,
    _ q: Int,
    _ U: [CGFloat],
    _ V: [CGFloat],
    _ P: [[TSWVector4]],
    _ u: CGFloat,
    _ v: CGFloat,
    _ target: TSWVector3,
) -> TSWVector3
```

### calcVolumePoint

```swift title="Declaration"
public static func calcVolumePoint(
    _ p: Int,
    _ q: Int,
    _ r: Int,
    _ U: [CGFloat],
    _ V: [CGFloat],
    _ W: [CGFloat],
    _ P: [[[TSWVector4]]],
    _ u: CGFloat,
    _ v: CGFloat,
    _ w: CGFloat,
    _ target: TSWVector3,
) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurveFacades.swift` and module `ThreeObjC`.

