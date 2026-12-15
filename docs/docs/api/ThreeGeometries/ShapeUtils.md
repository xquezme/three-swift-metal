---
title: "ShapeUtils"
sidebar_label: "ShapeUtils"
description: "Utility functions for 2D shapes and contours."
---

```swift title="Declaration"
public enum ShapeUtils: Sendable
```

Utility functions for 2D shapes and contours.

```js
const clockwise = THREE.ShapeUtils.isClockWise( contour );
const faces = THREE.ShapeUtils.triangulateShape( contour, holes );
```

```swift
let clockwise = ShapeUtils.isClockWise(contour)
let faces = ShapeUtils.triangulateShape(contour, holes)
```

## Methods

### area

```swift title="Declaration"
public static func area(_ contour: [Vector2]) -> CGFloat
```

Calculates the signed area of a 2D contour.

Counter-clockwise contours have a positive area and clockwise contours
have a negative area.

### isClockWise

```swift title="Declaration"
public static func isClockWise(_ pts: [Vector2]) -> Bool
```

Returns `true` if the contour uses a clockwise winding order.

### removeDupEndPts

```swift title="Declaration"
public static func removeDupEndPts(_ points: inout [Vector2])
```

Removes a trailing point that duplicates the first point of the contour.

### addContour

```swift title="Declaration"
public static func addContour(_ vertices: inout [CGFloat], _ contour: [Vector2])
```

Appends the coordinates of a contour to a flat vertex array.

### triangulateShape

```swift title="Declaration"
public static func triangulateShape(
    _ contour: [Vector2],
    _ holes: [[Vector2]],
) -> [[Int]]
```

Triangulates a shape contour with optional holes.

The coordinates of `contour` and every hole are triangulated with
`Earcut`; the returned faces are arrays of three vertex indices into
the concatenated `[contour, holes...]` vertex order.

Defined in `Sources/ThreeGeometries/Extrude/ShapeUtils.swift` and module `ThreeGeometries`.

