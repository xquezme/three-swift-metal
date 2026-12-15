---
title: "LineGeometry"
sidebar_label: "LineGeometry"
description: "A chain of vertices forming a polyline for wide-line rendering."
---

```swift title="Declaration"
public final class LineGeometry: LineSegmentsGeometry
```

A chain of vertices forming a polyline for wide-line rendering.

```js
const geometry = new LineGeometry();
geometry.setFromPoints( points );
```

```swift
let geometry = LineGeometry()
geometry.setFromPoints(points)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Methods

### setPositions

```swift title="Declaration"
public override func setPositions(_ array: [CGFloat]) -> Self
```

### setColors

```swift title="Declaration"
public override func setColors(_ array: [CGFloat]) -> Self
```

### setFromPoints

```swift title="Declaration"
public override func setFromPoints(_ points: [Vector3]) -> Self
```

Sets positions from a sequence of points.

### setFromPoints (2)

```swift title="Declaration"
public func setFromPoints(_ points: [Vector2]) -> Self
```

Sets positions from a sequence of 2D points.

### fromLine

```swift title="Declaration"
public func fromLine(_ line: Line) -> Self
```

Configures the geometry from a non-indexed line geometry.

Defined in `Sources/ThreeHelpers/Geometry/FatLineGeometries.swift` and module `ThreeHelpers`.

