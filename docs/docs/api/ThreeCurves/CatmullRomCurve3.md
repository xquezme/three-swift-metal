---
title: "CatmullRomCurve3"
sidebar_label: "CatmullRomCurve3"
description: "A curve representing a Catmull-Rom spline."
---

```swift title="Declaration"
open class CatmullRomCurve3: Curve<Vector3>
```

A curve representing a Catmull-Rom spline.

```js
//Create a closed wavey loop
const curve = new THREE.CatmullRomCurve3( [
	new THREE.Vector3( - 10, 0, 10 ),
	new THREE.Vector3( - 5, 5, 5 ),
	new THREE.Vector3( 0, 0, 0 ),
	new THREE.Vector3( 5, - 5, 5 ),
	new THREE.Vector3( 10, 0, 10 )
] );

const points = curve.getPoints( 50 );
```

```swift
// Create a closed wavey loop
let curve = CatmullRomCurve3([
    Vector3(-10, 0, 10),
    Vector3(-5, 5, 5),
    Vector3(0, 0, 0),
    Vector3(5, -5, 5),
    Vector3(10, 0, 10),
])

let points = curve.getPoints(50)
```

## Nested Types

### CurveType

```swift title="Declaration"
public enum CurveType: String, Sendable, Hashable, CaseIterable
```

The curve type used by the Catmull-Rom spline.

#### Enumeration Cases

##### centripetal

```swift title="Declaration"
case centripetal
```

##### chordal

```swift title="Declaration"
case chordal
```

##### catmullrom

```swift title="Declaration"
case catmullrom
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ points: [Vector3] = [],
    _ closed: Bool = false,
    _ curveType: CurveType = .centripetal,
    _ tension: CGFloat = 0.5,
)
```

## Properties

### points

```swift title="Declaration"
public var points: [Vector3] = []
```

The control points defining the curve.

### closed

```swift title="Declaration"
public var closed: Bool = false
```

Whether the curve is closed.

### curveType

```swift title="Declaration"
public var curveType: CurveType = .centripetal
```

The curve type.

### tension

```swift title="Declaration"
public var tension: CGFloat = 0.5
```

The tension of the curve for the `catmullrom` curve type.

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

Defined in `Sources/ThreeCurves/3D/CatmullRomCurve3.swift` and module `ThreeCurves`.

