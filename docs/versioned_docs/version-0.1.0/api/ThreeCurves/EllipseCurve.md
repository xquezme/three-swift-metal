---
title: "EllipseCurve"
sidebar_label: "EllipseCurve"
description: "A curve representing an ellipse."
---

```swift title="Declaration"
open class EllipseCurve: Curve<Vector2>
```

A curve representing an ellipse.

```js
const curve = new THREE.EllipseCurve(
	0, 0,
	10, 10,
	0, 2 * Math.PI,
	false,
	0
);

const points = curve.getPoints( 50 );
```

```swift
let curve = EllipseCurve(
    0, 0,
    10, 10,
    0, 2 * Float.pi,
    false,
    0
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
    _ aX: Float = 0,
    _ aY: Float = 0,
    _ xRadius: Float = 1,
    _ yRadius: Float = 1,
    _ aStartAngle: Float = 0,
    _ aEndAngle: Float = Float.pi * 2,
    _ aClockwise: Bool = false,
    _ aRotation: Float = 0
)
```

## Properties

### aX

```swift title="Declaration"
public var aX: Float = 0
```

The X center of the ellipse.

### aY

```swift title="Declaration"
public var aY: Float = 0
```

The Y center of the ellipse.

### xRadius

```swift title="Declaration"
public var xRadius: Float = 1
```

The radius of the ellipse in the x direction.

### yRadius

```swift title="Declaration"
public var yRadius: Float = 1
```

The radius of the ellipse in the y direction.

### aStartAngle

```swift title="Declaration"
public var aStartAngle: Float = 0
```

The start angle of the curve in radians, measured from the positive X axis.

### aEndAngle

```swift title="Declaration"
public var aEndAngle: Float = Float.pi * 2
```

The end angle of the curve in radians, measured from the positive X axis.

### aClockwise

```swift title="Declaration"
public var aClockwise: Bool = false
```

Whether the ellipse is drawn clockwise.

### aRotation

```swift title="Declaration"
public var aRotation: Float = 0
```

The rotation angle of the ellipse in radians, counterclockwise from the positive X axis.

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: Float) -> Vector2
```

Returns a point on the ellipse.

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

Defined in `Sources/ThreeCurves/EllipseCurve.swift` and module `ThreeCurves`.

