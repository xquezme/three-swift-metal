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
public func moveTo(_ x: Float, _ y: Float) -> Self
```

Creates a new path and moves its current point to the given coordinates.

### lineTo

```swift title="Declaration"
public func lineTo(_ x: Float, _ y: Float) -> Self
```

Adds a line segment to the current path.

### quadraticCurveTo

```swift title="Declaration"
public func quadraticCurveTo(_ aCPx: Float, _ aCPy: Float, _ aX: Float, _ aY: Float) -> Self
```

Adds a quadratic Bezier segment to the current path.

### bezierCurveTo

```swift title="Declaration"
public func bezierCurveTo(
    _ aCP1x: Float,
    _ aCP1y: Float,
    _ aCP2x: Float,
    _ aCP2y: Float,
    _ aX: Float,
    _ aY: Float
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

Defined in `Sources/ThreeCurves/ShapePath.swift` and module `ThreeCurves`.

