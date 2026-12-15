---
title: "CubicBezierCurve3"
sidebar_label: "CubicBezierCurve3"
description: "A curve representing a 3D cubic Bezier curve."
---

```swift title="Declaration"
open class CubicBezierCurve3: Curve<Vector3>
```

A curve representing a 3D cubic Bezier curve.

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ v0: Vector3 = Vector3(),
    _ v1: Vector3 = Vector3(),
    _ v2: Vector3 = Vector3(),
    _ v3: Vector3 = Vector3(),
)
```

## Properties

### v0

```swift title="Declaration"
public var v0: Vector3 = Vector3()
```

The start point.

### v1

```swift title="Declaration"
public var v1: Vector3 = Vector3()
```

The first control point.

### v2

```swift title="Declaration"
public var v2: Vector3 = Vector3()
```

The second control point.

### v3

```swift title="Declaration"
public var v3: Vector3 = Vector3()
```

The end point.

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Vector3
```

Returns a point on the curve.

### copy

```swift title="Declaration"
public override func copy(_ source: Curve<Vector3>) -> Self
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any]) -> Self
```

Defined in `Sources/ThreeCurves/3D/CubicBezierCurve3.swift` and module `ThreeCurves`.

