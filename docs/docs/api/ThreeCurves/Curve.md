---
title: "Curve"
sidebar_label: "Curve"
description: "An abstract base class for analytic curves with interpolation helpers."
---

```swift title="Declaration"
open class Curve<Point: CurvePoint>
```

An abstract base class for analytic curves with interpolation helpers.

```js
const curve = new THREE.LineCurve( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 1, 1 ) );
const point = curve.getPoint( 0.5 );
const spaced = curve.getSpacedPoints( 4 );
```

```swift
let curve = LineCurve(Vector2(0, 0), Vector2(1, 1))
let point = curve.getPoint(0.5)
let spaced = curve.getSpacedPoints(4)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a new curve.

## Properties

### type

```swift title="Declaration"
public var type: String = "Curve"
```

The type used for serialization and type detection.

### arcLengthDivisions

```swift title="Declaration"
public var arcLengthDivisions: Int = 200
```

The number of divisions used when computing cumulative segment lengths.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool = false
```

Set to `true` when curve parameters change so cached lengths are recomputed.

## Methods

### getPoint

```swift title="Declaration"
open func getPoint(_ t: CGFloat) -> Point
```

Returns a point on the curve for the interpolation factor `t` in `[0, 1]`.

### getPoint (2)

```swift title="Declaration"
public func getPoint(_ t: CGFloat, _ optionalTarget: inout Point) -> Point
```

Returns a point on the curve, writing the result into `optionalTarget`.

### getPointAt

```swift title="Declaration"
open func getPointAt(_ u: CGFloat) -> Point
```

Returns a point at the arc-length parameter `u` in `[0, 1]`.

### getPointAt (2)

```swift title="Declaration"
public func getPointAt(_ u: CGFloat, _ optionalTarget: inout Point) -> Point
```

Returns a point at the arc-length parameter `u`, writing into `optionalTarget`.

### getPoints

```swift title="Declaration"
open func getPoints(_ divisions: Int = 5) -> [Point]
```

Samples the curve at `divisions + 1` evenly spaced parameter values.

### getSpacedPoints

```swift title="Declaration"
open func getSpacedPoints(_ divisions: Int = 5) -> [Point]
```

Samples the curve at `divisions + 1` equally spaced arc lengths.

### getLength

```swift title="Declaration"
open func getLength() -> CGFloat
```

Returns the total arc length of the curve.

### getLengths

```swift title="Declaration"
open func getLengths() -> [CGFloat]
```

Returns cumulative segment lengths using `arcLengthDivisions`.

### getLengths (2)

```swift title="Declaration"
open func getLengths(_ divisions: Int) -> [CGFloat]
```

Returns cumulative segment lengths sampled over `divisions` intervals.

### updateArcLengths

```swift title="Declaration"
open func updateArcLengths()
```

Invalidates and recomputes the cumulative segment length cache.

### getUtoTmapping

```swift title="Declaration"
open func getUtoTmapping(_ u: CGFloat, _ distance: CGFloat? = nil) -> CGFloat
```

Maps an arc-length parameter `u` to a curve parameter `t`.

### getTangent

```swift title="Declaration"
open func getTangent(_ t: CGFloat) -> Point
```

Returns a unit tangent vector at the parameter `t`.

### getTangent (2)

```swift title="Declaration"
public func getTangent(_ t: CGFloat, _ optionalTarget: inout Point) -> Point
```

Returns a unit tangent vector at the parameter `t`, writing into `optionalTarget`.

### getTangentAt

```swift title="Declaration"
open func getTangentAt(_ u: CGFloat) -> Point
```

Returns a unit tangent vector at the arc-length parameter `u`.

### getTangentAt (2)

```swift title="Declaration"
public func getTangentAt(_ u: CGFloat, _ optionalTarget: inout Point) -> Point
```

Returns a unit tangent vector at `u`, writing into `optionalTarget`.

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new curve of the same type with copied values.

### copy

```swift title="Declaration"
open func copy(_ source: Curve<Point>) -> Self
```

Copies the values of `source` into this curve.

### toJSON

```swift title="Declaration"
open func toJSON() -> [String: Any]
```

Serializes the curve into a JSON-compatible dictionary.

### fromJSON

```swift title="Declaration"
open func fromJSON(_ json: [String: Any]) -> Self
```

Restores the curve from a serialized dictionary.

### computeFrenetFrames

```swift title="Declaration"
public func computeFrenetFrames(_ segments: Int, _ closed: Bool = false) -> FrenetFrames
```

Computes Frenet frames along a 3D curve.

Defined in `Sources/ThreeCurves/Core/Curve.swift` and module `ThreeCurves`.

