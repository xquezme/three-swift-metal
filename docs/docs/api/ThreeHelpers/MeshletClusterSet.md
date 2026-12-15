---
title: "MeshletClusterSet"
sidebar_label: "MeshletClusterSet"
description: "Clustered triangles and levels of detail for one geometry."
---

```swift title="Declaration"
public struct MeshletClusterSet: Sendable, Equatable
```

Clustered triangles and levels of detail for one geometry.

## Properties

### positions

```swift title="Declaration"
public let positions: [Vector3]
```

The vertex positions.

### normals

```swift title="Declaration"
public let normals: [Vector3]
```

The vertex normals.

### levels

```swift title="Declaration"
public let levels: [MeshletLevel]
```

The levels of detail, from the most to the least detailed.

### boundingBox

```swift title="Declaration"
public let boundingBox: Box3
```

The geometry bounding box.

### boundingSphere

```swift title="Declaration"
public let boundingSphere: Sphere
```

The geometry bounding sphere.

### clusters

```swift title="Declaration"
public var clusters: [MeshletCluster]
```

The clusters of the most detailed level.

### triangleCount

```swift title="Declaration"
public var triangleCount: Int
```

The triangle count of the most detailed level.

### lodCount

```swift title="Declaration"
public var lodCount: Int
```

The number of levels of detail.

### maxChunks

```swift title="Declaration"
public var maxChunks: Int
```

The number of clusters of the most detailed level.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

