---
title: "CurvePath"
sidebar_label: "CurvePath"
description: "A curve that joins a sequence of connected curves."
---

```swift title="Declaration"
open class CurvePath<Point: CurvePoint>: Curve<Point>
```

A curve that joins a sequence of connected curves.

```js
const path = new THREE.CurvePath();
path.add( new THREE.LineCurve( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 1, 1 ) ) );
const point = path.getPoint( 0.5 );
```

```swift
let path = CurvePath<Vector2>()
path.add(LineCurve(Vector2(0, 0), Vector2(1, 1)))
let point = path.getPoint(0.5)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### curves

```swift title="Declaration"
public var curves: [Curve<Point>] = []
```

The curves defining the path.

### autoClose

```swift title="Declaration"
public var autoClose: Bool = false
```

Whether the path is automatically closed by a line curve.

## Methods

### add

```swift title="Declaration"
public func add(_ curve: Curve<Point>)
```

Adds a curve to this curve path.

### closePath

```swift title="Declaration"
public func closePath() -> Self
```

Adds a line curve from the end of the path back to its start when needed.

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Point
```

Returns a point on the path at the interpolation factor `t`.

Returns a zero point when the path has no curves.

### getLength

```swift title="Declaration"
public override func getLength() -> CGFloat
```

Returns the total length of all curves in the path.

### updateArcLengths

```swift title="Declaration"
public override func updateArcLengths()
```

Invalidates the curve length cache and recomputes it.

### getCurveLengths

```swift title="Declaration"
public func getCurveLengths() -> [CGFloat]
```

Returns the cumulative lengths of the curves in the path.

### getSpacedPoints

```swift title="Declaration"
public override func getSpacedPoints(_ divisions: Int = 40) -> [Point]
```

Samples the path at `divisions + 1` equally spaced arc lengths.

### getPoints

```swift title="Declaration"
public override func getPoints(_ divisions: Int = 12) -> [Point]
```

Samples each curve in the path with a resolution chosen by curve type.

### copy

```swift title="Declaration"
public override func copy(_ source: Curve<Point>) -> Self
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any]) -> Self
```

Defined in `Sources/ThreeCurves/2D/CurvePath.swift` and module `ThreeCurves`.

