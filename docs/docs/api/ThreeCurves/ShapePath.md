---
title: "ShapePath"
sidebar_label: "ShapePath"
description: "A series of paths that can be converted into an array of shapes."
---

```swift title="Declaration"
public class ShapePath
```

A series of paths that can be converted into an array of shapes.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### type

```swift title="Declaration"
public var type: String = "ShapePath"
```

The type used for type detection.

### color

```swift title="Declaration"
public var color = Color()
```

The color of the shape path.

### subPaths

```swift title="Declaration"
public var subPaths: [Path] = []
```

The paths generated for this shape path.

### currentPath

```swift title="Declaration"
public var currentPath: Path?
```

The current path being generated.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Custom data attached to the shape path, such as SVG style information.

## Methods

### moveTo

```swift title="Declaration"
public func moveTo(_ x: CGFloat, _ y: CGFloat) -> Self
```

Creates a new path and moves its current point to the given coordinates.

### lineTo

```swift title="Declaration"
public func lineTo(_ x: CGFloat, _ y: CGFloat) -> Self
```

Adds a line segment to the current path.

### quadraticCurveTo

```swift title="Declaration"
public func quadraticCurveTo(_ aCPx: CGFloat, _ aCPy: CGFloat, _ aX: CGFloat, _ aY: CGFloat) -> Self
```

Adds a quadratic Bezier segment to the current path.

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

Adds a cubic Bezier segment to the current path.

### splineThru

```swift title="Declaration"
public func splineThru(_ pts: [Vector2]) -> Self
```

Adds a spline through the given points to the current path.

### toShapes

```swift title="Declaration"
public func toShapes() -> [Shape]
```

Converts the sub-paths into an array of shapes using their winding and fill rule.

Defined in `Sources/ThreeCurves/2D/ShapePath.swift` and module `ThreeCurves`.

