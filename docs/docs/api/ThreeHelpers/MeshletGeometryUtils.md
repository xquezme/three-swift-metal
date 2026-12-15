---
title: "MeshletGeometryUtils"
sidebar_label: "MeshletGeometryUtils"
description: "Meshlet geometry generation helpers."
---

```swift title="Declaration"
public enum MeshletGeometryUtils
```

Meshlet geometry generation helpers.

```js
const data = createMeshlets( geometry );
```

```swift
let data = try MeshletGeometryUtils.createMeshlets(geometry)
```

## Properties

### MESHLET_SIZE

```swift title="Declaration"
public static let MESHLET_SIZE = 64
```

Maximum triangles in one meshlet chunk.

### MAX_LODS

```swift title="Declaration"
public static let MAX_LODS = 6
```

Maximum number of simplified LOD levels.

## Methods

### createMeshlets

```swift title="Declaration"
public static func createMeshlets(
    _ geometry: BufferGeometry,
    group: GeometryGroup? = nil,
) throws -> MeshletGeometryData
```

Creates chunked meshlet buffers for a geometry.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletGeometryUtils.swift` and module `ThreeHelpers`.

