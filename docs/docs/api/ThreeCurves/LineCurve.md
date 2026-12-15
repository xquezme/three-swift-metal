---
title: "LineCurve"
sidebar_label: "LineCurve"
description: "A curve representing a 2D line segment."
---

```swift title="Declaration"
open class LineCurve: Curve<Vector2>
```

A curve representing a 2D line segment.

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ v1: Vector2 = Vector2(),
    _ v2: Vector2 = Vector2(),
)
```

## Properties

### v1

```swift title="Declaration"
public var v1: Vector2 = Vector2()
```

The start point.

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

Returns a point on the line.

### getPointAt

```swift title="Declaration"
public override func getPointAt(_ u: CGFloat) -> Vector2
```

Returns a point on the line at the arc-length parameter `u`.

### getTangent

```swift title="Declaration"
public override func getTangent(_ t: CGFloat) -> Vector2
```

Returns the unit tangent of the line.

### getTangentAt

```swift title="Declaration"
public override func getTangentAt(_ u: CGFloat) -> Vector2
```

Returns the unit tangent of the line at `u`.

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

Defined in `Sources/ThreeCurves/2D/LineCurve.swift` and module `ThreeCurves`.

