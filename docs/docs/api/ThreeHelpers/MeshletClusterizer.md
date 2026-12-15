---
title: "MeshletClusterizer"
sidebar_label: "MeshletClusterizer"
description: "Builds meshlet clusters and simplified levels of detail from triangles."
---

```swift title="Declaration"
public enum MeshletClusterizer
```

Builds meshlet clusters and simplified levels of detail from triangles.

## Properties

### meshletSize

```swift title="Declaration"
public static let meshletSize = 64
```

The maximum triangles in one meshlet.

### maxMeshletVertices

```swift title="Declaration"
public static let maxMeshletVertices = 192
```

The maximum vertices in one meshlet.

### maxLODs

```swift title="Declaration"
public static let maxLODs = 6
```

The maximum number of levels of detail.

### lodRatios

```swift title="Declaration"
public static let lodRatios: [CGFloat] = [1.0, 0.55, 0.25, 0.1, 0.04, 0.015]
```

The target triangle ratios of the levels of detail.

## Methods

### cluster

```swift title="Declaration"
public static func cluster(
    positions: [Vector3],
    normals: [Vector3]? = nil,
    indices: [UInt32]? = nil,
    maxTriangles: Int = meshletSize,
    maxVertices: Int = maxMeshletVertices,
) throws -> MeshletClusterSet
```

Builds one cluster level from positions and triangles.

```js
const meshlets = MeshoptClusterizer.buildMeshlets( indices, positions, 3, 192, 64, 0.25 );
```

```swift
let set = try MeshletClusterizer.cluster(positions: positions, indices: indices)
```

### clusterWithLODs

```swift title="Declaration"
public static func clusterWithLODs(
    positions: [Vector3],
    normals: [Vector3]? = nil,
    indices: [UInt32]? = nil,
    maxTriangles: Int = meshletSize,
    maxVertices: Int = maxMeshletVertices,
    ratios: [CGFloat] = lodRatios,
) throws -> MeshletClusterSet
```

Builds clusters and a simplified level-of-detail chain.

```js
const data = createMeshlets( geometry );
```

```swift
let data = try MeshletClusterizer.createMeshletData(from: geometry)
```

### createMeshletData

```swift title="Declaration"
public static func createMeshletData(
    from geometry: BufferGeometry,
    group: GeometryGroup? = nil,
) throws -> MeshletGeometryData
```

Builds compatible meshlet buffers for a geometry.

```js
const data = createMeshlets( geometry );
```

```swift
let data = try MeshletClusterizer.createMeshletData(from: geometry)
```

### createMeshlets

```swift title="Declaration"
public static func createMeshlets(
    from geometry: BufferGeometry,
    group: GeometryGroup? = nil,
) throws -> MeshletGeometryData
```

Alias for `createMeshletData(from:group:)`.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

