---
title: "LineSegments2"
sidebar_label: "LineSegments2"
description: "A mesh that renders line segments as screen-space or world-space quads."
---

```swift title="Declaration"
open class LineSegments2: Mesh
```

A mesh that renders line segments as screen-space or world-space quads.

```js
const lines = new LineSegments2( geometry, material );
```

```swift
let lines = LineSegments2(geometry: geometry, material: material)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(geometry: LineSegmentsGeometry, material: LineMaterial = LineMaterial())
```

Creates a line segments mesh with the given geometry and material.

## Properties

### isLineSegments2

```swift title="Declaration"
public let isLineSegments2: Bool = true
```

Whether this object is a fat line segments mesh.

### lineDistances

```swift title="Declaration"
public var lineDistances: [CGFloat] = []
```

Line segment distances for dashed rendering.

## Methods

### setPositions

```swift title="Declaration"
public func setPositions(_ array: [CGFloat]) -> Self
```

Sets segment start and end positions.

### setColors

```swift title="Declaration"
public func setColors(_ array: [CGFloat]) -> Self
```

Sets segment start and end colors.

### computeLineDistances

```swift title="Declaration"
public func computeLineDistances()
```

Computes cumulative line distances for dashed lines.

Defined in `Sources/ThreeHelpers/Geometry/FatLineObjects.swift` and module `ThreeHelpers`.

