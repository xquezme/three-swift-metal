---
title: "TSWCurves"
sidebar_label: "TSWCurves"
description: "Public class TSWCurves in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCurves: NSObject
```

## Properties

### typeNames

```swift title="Declaration"
@objc public static let typeNames: [String] = [
    "ArcCurve",
    "CatmullRomCurve3",
    "CubicBezierCurve",
    "CubicBezierCurve3",
    "EllipseCurve",
    "LineCurve",
    "LineCurve3",
    "QuadraticBezierCurve",
    "QuadraticBezierCurve3",
    "SplineCurve",
]
```

## Methods

### makeCurve2D

```swift title="Declaration"
public static func makeCurve2D(_ type: String) -> TSWCurve2?
```

### makeCurve3D

```swift title="Declaration"
public static func makeCurve3D(_ type: String) -> TSWCurve3?
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurveFacades.swift` and module `ThreeObjC`.

