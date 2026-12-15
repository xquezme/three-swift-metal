---
title: "BufferGeometryUtils"
sidebar_label: "BufferGeometryUtils"
description: "Utility functions for merging, copying, and modifying buffer geometries."
---

```swift title="Declaration"
public enum BufferGeometryUtils
```

Utility functions for merging, copying, and modifying buffer geometries.

```js
import * as BufferGeometryUtils from 'three/addons/utils/BufferGeometryUtils.js';
const merged = BufferGeometryUtils.mergeGeometries( [ geometryA, geometryB ] );
```

```swift
let merged = BufferGeometryUtils.mergeGeometries([geometryA, geometryB])
```

## Methods

### mergeGeometries

```swift title="Declaration"
public static func mergeGeometries(
    _ geometries: [BufferGeometry],
    useGroups: Bool = false,
) -> BufferGeometry?
```

Merges a set of geometries into one geometry.

### mergeAttributes

```swift title="Declaration"
public static func mergeAttributes(_ attributes: [any GeometryAttribute]) -> BufferAttribute?
```

Merges a set of compatible attributes into one attribute.

### deepCloneAttribute

```swift title="Declaration"
public static func deepCloneAttribute(_ attribute: any GeometryAttribute) -> BufferAttribute
```

Performs a deep clone of the given attribute.

### interleaveAttributes

```swift title="Declaration"
public static func interleaveAttributes(
    _ attributes: [any GeometryAttribute]
) -> [InterleavedBufferAttribute]?
```

Interleaves a set of attributes that share one buffer.

### deinterleaveAttribute

```swift title="Declaration"
public static func deinterleaveAttribute(_ attribute: any GeometryAttribute) -> BufferAttribute
```

Returns a new non-interleaved version of the given attribute.

### deinterleaveGeometry

```swift title="Declaration"
public static func deinterleaveGeometry(_ geometry: BufferGeometry)
```

Deinterleaves all attributes on the given geometry.

### estimateBytesUsed

```swift title="Declaration"
public static func estimateBytesUsed(_ geometry: BufferGeometry) -> Int
```

Returns the estimated number of bytes used by the geometry attributes.

### mergeVertices

```swift title="Declaration"
public static func mergeVertices(_ geometry: BufferGeometry, tolerance: CGFloat = 1e-4) -> BufferGeometry
```

Returns a new geometry with close vertices merged.

### toTrianglesDrawMode

```swift title="Declaration"
public static func toTrianglesDrawMode(_ geometry: BufferGeometry, drawMode: Int) -> BufferGeometry
```

Converts a triangle fan or strip geometry to a triangles draw mode.

### computeMorphedAttributes

```swift title="Declaration"
public static func computeMorphedAttributes(
    _ object: Mesh
) -> (
    positionAttribute: (any GeometryAttribute)?,
    normalAttribute: (any GeometryAttribute)?,
    morphedPositionAttribute: BufferAttribute,
    morphedNormalAttribute: BufferAttribute
)
```

Computes morphed position and normal attributes for a mesh.

### mergeGroups

```swift title="Declaration"
public static func mergeGroups(_ geometry: BufferGeometry) -> BufferGeometry
```

Merges the geometry groups by material index.

### toCreasedNormals

```swift title="Declaration"
public static func toCreasedNormals(_ geometry: BufferGeometry, creaseAngle: CGFloat = .pi / 3) -> BufferGeometry
```

Creates smooth normals that preserve creases above the given angle.

### remapAttribute

```swift title="Declaration"
public static func remapAttribute(
    _ attribute: any GeometryAttribute,
    _ sourceIndices: [Int],
    _ buffers: inout [ObjectIdentifier: InterleavedBuffer],
) -> any GeometryAttribute
```

Copies attribute entries in the order specified by source vertex indices.

### remapAttribute (2)

```swift title="Declaration"
public static func remapAttribute(
    _ attribute: any GeometryAttribute,
    _ sourceIndices: [Int],
) -> any GeometryAttribute
```

Copies attribute entries in the order specified by source vertex indices.

### computeMikkTSpaceTangents

```swift title="Declaration"
public static func computeMikkTSpaceTangents(
    _ geometry: BufferGeometry,
    negateSign: Bool = true,
) -> BufferGeometry
```

Computes tangent attributes for a geometry with position, normal, and uv attributes.

Defined in `Sources/ThreeHelpers/Geometry/BufferGeometryUtils.swift` and module `ThreeHelpers`.

