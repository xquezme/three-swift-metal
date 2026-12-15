---
title: "MeshletGeometryData"
sidebar_label: "MeshletGeometryData"
description: "Chunked meshlet buffers and accessors."
---

```swift title="Declaration"
public final class MeshletGeometryData
```

Chunked meshlet buffers and accessors.

## Properties

### vertexArray

```swift title="Declaration"
public let vertexArray: [CGFloat]
```

### stride

```swift title="Declaration"
public let stride: Int
```

### indexArray

```swift title="Declaration"
public let indexArray: [UInt32]
```

### chunkArray

```swift title="Declaration"
public let chunkArray: [CGFloat]
```

### chunkCount

```swift title="Declaration"
public let chunkCount: Int
```

### lodOffsets

```swift title="Declaration"
public let lodOffsets: [Vector4]
```

### lodTriangleEnds

```swift title="Declaration"
public let lodTriangleEnds: [Int]
```

### maxChunks

```swift title="Declaration"
public let maxChunks: Int
```

### lodCount

```swift title="Declaration"
public var lodCount: Int
```

### attributeNames

```swift title="Declaration"
public let attributeNames: [String]
```

### layoutKey

```swift title="Declaration"
public let layoutKey: String
```

### geometry

```swift title="Declaration"
public let geometry: BufferGeometry
```

### boundingSphere

```swift title="Declaration"
public let boundingSphere: Sphere
```

### boundingBox

```swift title="Declaration"
public let boundingBox: Box3
```

## Methods

### position

```swift title="Declaration"
public func position(_ vertex: Int) -> Vector3
```

Returns the position of a meshlet vertex.

### normal

```swift title="Declaration"
public func normal(_ vertex: Int) -> Vector3
```

Returns the normal of a meshlet vertex.

### uv

```swift title="Declaration"
public func uv(_ vertex: Int) -> Vector2
```

Returns the UV of a meshlet vertex.

### hasAttribute

```swift title="Declaration"
public func hasAttribute(_ name: String) -> Bool
```

Returns whether the geometry has the named attribute.

### chunkBounds

```swift title="Declaration"
public func chunkBounds(_ chunk: Int) -> Vector4
```

Returns the chunk bounding sphere as `(center xyz, radius)`.

### chunkCone

```swift title="Declaration"
public func chunkCone(_ chunk: Int) -> Vector4
```

Returns the chunk cone data as a four-component vector.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletGeometryUtils.swift` and module `ThreeHelpers`.

