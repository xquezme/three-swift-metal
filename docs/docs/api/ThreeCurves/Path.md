---
title: "Path"
sidebar_label: "Path"
description: "A 2D path representation with methods similar to the 2D Canvas API."
---

```swift title="Declaration"
open class Path: CurvePath<Vector2>
```

A 2D path representation with methods similar to the 2D Canvas API.

```js
const path = new THREE.Path();
path.lineTo( 0, 0.8 );
path.quadraticCurveTo( 0, 1, 0.2, 1 );
path.lineTo( 1, 1 );
const points = path.getPoints();
```

```swift
let path = Path()
path.lineTo(0, 0.8)
path.quadraticCurveTo(0, 1, 0.2, 1)
path.lineTo(1, 1)
let points = path.getPoints()
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ points: [Vector2]? = nil)
```

## Properties

### currentPoint

```swift title="Declaration"
public var currentPoint: Vector2 = Vector2()
```

The current offset of the path. New curves start here.

## Methods

### setFromPoints

```swift title="Declaration"
public func setFromPoints(_ points: [Vector2]) -> Self
```

Creates a path from the given points as a sequence of `LineCurve` instances.

### moveTo

```swift title="Declaration"
public func moveTo(_ x: CGFloat, _ y: CGFloat) -> Self
```

Moves `currentPoint` to the given point.

### lineTo

```swift title="Declaration"
public func lineTo(_ x: CGFloat, _ y: CGFloat) -> Self
```

Adds a `LineCurve` from the current point to the given point.

### quadraticCurveTo

```swift title="Declaration"
public func quadraticCurveTo(_ aCPx: CGFloat, _ aCPy: CGFloat, _ aX: CGFloat, _ aY: CGFloat) -> Self
```

Adds a `QuadraticBezierCurve` from the current point to the end point.

### bezierCurveTo

```swift title="Declaration"
public func bezierCurveTo(
    _ aCP1x: CGFloat,
    _ aCP1y: CGFloat,
    _ aCP2x: CGFloat,
    _ aCP2y: CGFloat,
    _ aX: CGFloat,
    _ aY: CGFloat,
) -> Self
```

Adds a `CubicBezierCurve` from the current point to the end point.

### splineThru

```swift title="Declaration"
public func splineThru(_ pts: [Vector2]) -> Self
```

Adds a `SplineCurve` through the given points starting at the current point.

### arc

```swift title="Declaration"
public func arc(
    _ aX: CGFloat = 0,
    _ aY: CGFloat = 0,
    _ aRadius: CGFloat = 1,
    _ aStartAngle: CGFloat = 0,
    _ aEndAngle: CGFloat = CGFloat.pi * 2,
    _ aClockwise: Bool = false,
) -> Self
```

Adds a circular arc as an `EllipseCurve` positioned relative to the current point.

### absarc

```swift title="Declaration"
public func absarc(
    _ aX: CGFloat = 0,
    _ aY: CGFloat = 0,
    _ aRadius: CGFloat = 1,
    _ aStartAngle: CGFloat = 0,
    _ aEndAngle: CGFloat = CGFloat.pi * 2,
    _ aClockwise: Bool = false,
) -> Self
```

Adds an absolutely positioned circular arc as an `EllipseCurve`.

### ellipse

```swift title="Declaration"
public func ellipse(
    _ aX: CGFloat = 0,
    _ aY: CGFloat = 0,
    _ xRadius: CGFloat = 1,
    _ yRadius: CGFloat = 1,
    _ aStartAngle: CGFloat = 0,
    _ aEndAngle: CGFloat = CGFloat.pi * 2,
    _ aClockwise: Bool = false,
    _ aRotation: CGFloat = 0,
) -> Self
```

Adds an ellipse as an `EllipseCurve` positioned relative to the current point.

### absellipse

```swift title="Declaration"
public func absellipse(
    _ aX: CGFloat = 0,
    _ aY: CGFloat = 0,
    _ xRadius: CGFloat = 1,
    _ yRadius: CGFloat = 1,
    _ aStartAngle: CGFloat = 0,
    _ aEndAngle: CGFloat = CGFloat.pi * 2,
    _ aClockwise: Bool = false,
    _ aRotation: CGFloat = 0,
) -> Self
```

Adds an absolutely positioned ellipse as an `EllipseCurve`.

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

Defined in `Sources/ThreeCurves/2D/Path.swift` and module `ThreeCurves`.

