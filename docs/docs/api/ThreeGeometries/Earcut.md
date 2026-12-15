---
title: "Earcut"
sidebar_label: "Earcut"
description: "An implementation of the earcut polygon triangulation algorithm."
---

```swift title="Declaration"
public enum Earcut: Sendable
```

An implementation of the earcut polygon triangulation algorithm.

The implementation uses the mapbox/earcut algorithm used by
Three.js. Faces are returned as a flat array of vertex index triples.

```js
const triangles = THREE.Earcut.triangulate( [ 0, 0, 1, 0, 0, 1 ] );
```

```swift
let triangles = Earcut.triangulate([0, 0, 1, 0, 0, 1])
```

## Methods

### triangulate

```swift title="Declaration"
public static func triangulate(
    _ data: [CGFloat],
    _ holeIndices: [Int] = [],
    _ dim: Int = 2,
) -> [Int]
```

Triangulates 2D points and optional holes.

- Parameters:
  - data: Flat array of point coordinates.
  - holeIndices: Starting vertex index of each hole in `data`.
  - dim: Number of coordinates per vertex.
- Returns: Vertex indices grouped in triples, one triple per triangle.

Defined in `Sources/ThreeGeometries/Core/Earcut.swift` and module `ThreeGeometries`.

