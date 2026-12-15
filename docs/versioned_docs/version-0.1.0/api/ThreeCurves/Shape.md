---
title: "Shape"
sidebar_label: "Shape"
description: "A 2D shape defined by a path with optional holes."
---

```swift title="Declaration"
open class Shape: Path
```

A 2D shape defined by a path with optional holes.

```js
const heartShape = new THREE.Shape();
heartShape.moveTo( 25, 25 );
heartShape.bezierCurveTo( 25, 25, 20, 0, 0, 0 );
heartShape.bezierCurveTo( - 30, 0, - 30, 35, - 30, 35 );
heartShape.bezierCurveTo( - 30, 55, - 10, 77, 25, 95 );
heartShape.bezierCurveTo( 60, 77, 80, 55, 80, 35 );
heartShape.bezierCurveTo( 80, 35, 80, 0, 50, 0 );
heartShape.bezierCurveTo( 35, 0, 25, 25, 25, 25 );
const contours = heartShape.extractPoints( 12 );
```

```swift
let heartShape = Shape()
heartShape.moveTo(25, 25)
heartShape.bezierCurveTo(25, 25, 20, 0, 0, 0)
heartShape.bezierCurveTo(-30, 0, -30, 35, -30, 35)
heartShape.bezierCurveTo(-30, 55, -10, 77, 25, 95)
heartShape.bezierCurveTo(60, 77, 80, 55, 80, 35)
heartShape.bezierCurveTo(80, 35, 80, 0, 50, 0)
heartShape.bezierCurveTo(35, 0, 25, 25, 25, 25)
let contours = heartShape.extractPoints(12)
```

## Nested Types

### ExtractPoints

```swift title="Declaration"
public struct ExtractPoints: Sendable, Equatable
```

The shape contour and its hole contours.

```js
const { shape, holes } = shape.extractPoints( 12 );
```

```swift
let contours = shape.extractPoints(12)
let points = contours.shape
let holePoints = contours.holes
```

#### Initializers

##### init

```swift title="Declaration"
public init(shape: [Vector2] = [], holes: [[Vector2]] = [])
```

#### Properties

##### shape

```swift title="Declaration"
public var shape: [Vector2]
```

##### holes

```swift title="Declaration"
public var holes: [[Vector2]]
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

### uuid

```swift title="Declaration"
public var uuid: String = MathUtils.generateUUID()
```

The UUID of the shape.

### holes

```swift title="Declaration"
public var holes: [Path] = []
```

The holes of the shape. Hole contours use the opposite winding order of the outer shape.

## Methods

### getPointsHoles

```swift title="Declaration"
public func getPointsHoles(_ divisions: Int) -> [[Vector2]]
```

Returns the points of each hole contour sampled at `divisions`.

### extractPoints

```swift title="Declaration"
public func extractPoints(_ divisions: Int) -> ExtractPoints
```

Returns the sampled outer contour and hole contours.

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

Defined in `Sources/ThreeCurves/Shape.swift` and module `ThreeCurves`.

