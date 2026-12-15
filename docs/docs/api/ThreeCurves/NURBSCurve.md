---
title: "NURBSCurve"
sidebar_label: "NURBSCurve"
description: "A NURBS curve using homogeneous control points."
---

```swift title="Declaration"
public final class NURBSCurve: Curve<Vector3>
```

A NURBS curve using homogeneous control points.

```js
const curve = new NURBSCurve( degree, knots, controlPoints );
```

```swift
let curve = NURBSCurve(degree: degree, knots: knots, controlPoints: controlPoints)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(
    degree: Int,
    knots: [CGFloat],
    controlPoints: [Vector4],
    startKnot: Int? = nil,
    endKnot: Int? = nil,
)
```

Creates a NURBS curve.

### init (3)

```swift title="Declaration"
public convenience init(
    degree: Int,
    knots: [CGFloat],
    controlPoints: [Vector3],
    startKnot: Int? = nil,
    endKnot: Int? = nil,
)
```

Creates a NURBS curve from 3D control points with unit weights.

### init (4)

```swift title="Declaration"
public convenience init(
    degree: Int,
    knots: [CGFloat],
    controlPoints: [Vector2],
    startKnot: Int? = nil,
    endKnot: Int? = nil,
)
```

Creates a NURBS curve from 2D control points with unit weights.

## Properties

### degree

```swift title="Declaration"
public var degree: Int = 0
```

The NURBS degree.

### knots

```swift title="Declaration"
public var knots: [CGFloat] = []
```

The knot vector.

### controlPoints

```swift title="Declaration"
public var controlPoints: [Vector4] = []
```

The homogeneous control points.

### startKnot

```swift title="Declaration"
public var startKnot: Int = 0
```

The start knot index.

### endKnot

```swift title="Declaration"
public var endKnot: Int = 0
```

The end knot index.

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Vector3
```

Returns the curve point at parameter `t`.

### getTangent

```swift title="Declaration"
public override func getTangent(_ t: CGFloat) -> Vector3
```

Returns the unit tangent at parameter `t`.

### copy

```swift title="Declaration"
public override func copy(_ source: Curve<Vector3>) -> Self
```

Copies another NURBS curve.

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

Serializes the curve to a JSON-compatible dictionary.

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any]) -> Self
```

Restores the curve from a serialized dictionary.

Defined in `Sources/ThreeCurves/NURBS/NURBSCurve.swift` and module `ThreeCurves`.

