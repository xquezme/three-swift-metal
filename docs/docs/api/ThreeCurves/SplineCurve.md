---
title: "SplineCurve"
sidebar_label: "SplineCurve"
description: "A curve representing a 2D spline."
---

```swift title="Declaration"
open class SplineCurve: Curve<Vector2>
```

A curve representing a 2D spline.

```js
// Create a sine-like wave
const curve = new THREE.SplineCurve( [
	new THREE.Vector2( - 10, 0 ),
	new THREE.Vector2( - 5, 5 ),
	new THREE.Vector2( 0, 0 ),
	new THREE.Vector2( 5, - 5 ),
	new THREE.Vector2( 10, 0 )
] );

const points = curve.getPoints( 50 );
```

```swift
let curve = SplineCurve([
    Vector2(-10, 0),
    Vector2(-5, 5),
    Vector2(0, 0),
    Vector2(5, -5),
    Vector2(10, 0),
])

let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ points: [Vector2] = [])
```

## Properties

### points

```swift title="Declaration"
public var points: [Vector2] = []
```

The control points defining the curve.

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

Defined in `Sources/ThreeCurves/2D/SplineCurve.swift` and module `ThreeCurves`.

