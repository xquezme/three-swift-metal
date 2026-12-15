---
title: "Object3DBoundsSource"
sidebar_label: "Object3DBoundsSource"
description: "A scene-graph object that supplies bounds and geometry data to Box3 and Frustum."
---

```swift title="Declaration"
public protocol Object3DBoundsSource
```

A scene-graph object that supplies bounds and geometry data to `Box3` and `Frustum`.

The concrete `Object3D` and its renderable subclasses conform to this protocol; the math module stays independent of the scene graph.

```js
const box = new THREE.Box3().setFromObject( mesh );
```

```swift
let box = Box3().setFromObject(mesh)
```

## Properties

### matrixWorld

```swift title="Declaration"
var matrixWorld: Matrix4
```

The object's world matrix.

### boundsIsMesh

```swift title="Declaration"
var boundsIsMesh: Bool
```

Whether the object is a mesh with per-vertex positions.

### boundsIsInstancedMesh

```swift title="Declaration"
var boundsIsInstancedMesh: Bool
```

Whether the object is an instanced mesh.

### boundsIsBatchedMesh

```swift title="Declaration"
var boundsIsBatchedMesh: Bool
```

Whether the object is a batched mesh.

### boundsChildren

```swift title="Declaration"
var boundsChildren: [any Object3DBoundsSource]
```

The object's children, exposed as bounds sources.

### boundsBoundingBox

```swift title="Declaration"
var boundsBoundingBox: Box3?
```

The object-level bounding box, if the object caches one.

### boundsGeometryBoundingBox

```swift title="Declaration"
var boundsGeometryBoundingBox: Box3?
```

The geometry-level bounding box, if the object has geometry.

### boundsBoundingSphere

```swift title="Declaration"
var boundsBoundingSphere: Sphere?
```

The object-level bounding sphere, if the object caches one.

### boundsGeometryBoundingSphere

```swift title="Declaration"
var boundsGeometryBoundingSphere: Sphere?
```

The geometry-level bounding sphere, if the object has geometry.

### boundsPositionAttribute

```swift title="Declaration"
var boundsPositionAttribute: (any BufferAttributeReadable)?
```

The 3D position attribute of the object's geometry, if present.

### boundsIsMesh (2)

```swift title="Declaration"
public var boundsIsMesh: Bool
```

### boundsIsInstancedMesh (2)

```swift title="Declaration"
public var boundsIsInstancedMesh: Bool
```

### boundsIsBatchedMesh (2)

```swift title="Declaration"
public var boundsIsBatchedMesh: Bool
```

### boundsChildren (2)

```swift title="Declaration"
public var boundsChildren: [any Object3DBoundsSource]
```

### boundsBoundingBox (2)

```swift title="Declaration"
public var boundsBoundingBox: Box3?
```

### boundsGeometryBoundingBox (2)

```swift title="Declaration"
public var boundsGeometryBoundingBox: Box3?
```

### boundsBoundingSphere (2)

```swift title="Declaration"
public var boundsBoundingSphere: Sphere?
```

### boundsGeometryBoundingSphere (2)

```swift title="Declaration"
public var boundsGeometryBoundingSphere: Sphere?
```

### boundsPositionAttribute (2)

```swift title="Declaration"
public var boundsPositionAttribute: (any BufferAttributeReadable)?
```

## Methods

### updateBoundsWorldMatrix

```swift title="Declaration"
func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool)
```

Updates the object's world matrix.

### boundsVertexPosition

```swift title="Declaration"
func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

Reads a vertex position from the object's geometry.

### updateBoundsWorldMatrix (2)

```swift title="Declaration"
public func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool)
```

### boundsVertexPosition (2)

```swift title="Declaration"
public func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

Defined in `Sources/ThreeMath/Camera/Object3DBoundsSource.swift` and module `ThreeMath`.

