---
title: "QuadraticBezierCurve3"
sidebar_label: "QuadraticBezierCurve3"
description: "A curve representing a 3D quadratic Bezier curve."
---

```swift title="Declaration"
open class QuadraticBezierCurve3: Curve<Vector3>
```

A curve representing a 3D quadratic Bezier curve.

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

The control point.

### v2

```swift title="Declaration"
public var v2: Vector3 = Vector3()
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

Defined in `Sources/ThreeCurves/3D/QuadraticBezierCurve3.swift` and module `ThreeCurves`.

