---
title: "Line2"
sidebar_label: "Line2"
description: "A connected polyline rendered as fat line segments."
---

```swift title="Declaration"
public final class Line2: LineSegments2
```

A connected polyline rendered as fat line segments.

```js
const line = new Line2( geometry, material );
```

```swift
let line = Line2(geometry: geometry, material: material)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public override init(geometry: LineSegmentsGeometry, material: LineMaterial = LineMaterial())
```

### init (3)

```swift title="Declaration"
public convenience init(points: [Vector3], material: LineMaterial = LineMaterial())
```

Creates a line from polyline points.

## Properties

### isLine2

```swift title="Declaration"
public let isLine2: Bool = true
```

Whether this object is a fat line.

Defined in `Sources/ThreeHelpers/Geometry/FatLineObjects.swift` and module `ThreeHelpers`.

