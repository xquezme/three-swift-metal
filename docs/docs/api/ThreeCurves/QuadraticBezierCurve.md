---
title: "QuadraticBezierCurve"
sidebar_label: "QuadraticBezierCurve"
description: "A curve representing a 2D quadratic Bezier curve."
---

```swift title="Declaration"
open class QuadraticBezierCurve: Curve<Vector2>
```

A curve representing a 2D quadratic Bezier curve.

```js
const curve = new THREE.QuadraticBezierCurve(
	new THREE.Vector2( - 10, 0 ),
	new THREE.Vector2( 20, 15 ),
	new THREE.Vector2( 10, 0 )
);

const points = curve.getPoints( 50 );
```

```swift
let curve = QuadraticBezierCurve(
    Vector2(-10, 0),
    Vector2(20, 15),
    Vector2(10, 0)
)

let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ v0: Vector2 = Vector2(),
    _ v1: Vector2 = Vector2(),
    _ v2: Vector2 = Vector2(),
)
```

## Properties

### v0

```swift title="Declaration"
public var v0: Vector2 = Vector2()
```

The start point.

### v1

```swift title="Declaration"
public var v1: Vector2 = Vector2()
```

The control point.

### v2

```swift title="Declaration"
public var v2: Vector2 = Vector2()
```

The end point.

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Vector2
```

Returns a point on the curve.

### copy

```swift title="Declaration"
public override func copy(_ source: Curve<Vector2>) -> Self
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any]) -> Self
```

Defined in `Sources/ThreeCurves/2D/QuadraticBezierCurve.swift` and module `ThreeCurves`.

