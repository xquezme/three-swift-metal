---
title: "SkinnedMesh"
sidebar_label: "SkinnedMesh"
description: "A mesh deformed by a Skeleton."
---

```swift title="Declaration"
open class SkinnedMesh: Mesh
```

A mesh deformed by a `Skeleton`.

```js
const mesh = new THREE.SkinnedMesh( geometry, material );
mesh.bind( skeleton );
```

```swift
let mesh = SkinnedMesh(geometry, material)
mesh.bind(skeleton)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### bindMode

```swift title="Declaration"
public var bindMode: BindMode = AttachedBindMode
```

The binding mode used between the mesh and its skeleton.

### bindMatrix

```swift title="Declaration"
public var bindMatrix: Matrix4 = Matrix4()
```

The base matrix used for the bound bone transforms.

### bindMatrixInverse

```swift title="Declaration"
public var bindMatrixInverse: Matrix4 = Matrix4()
```

The inverse of the base bind matrix.

### skeleton

```swift title="Declaration"
public var skeleton: Skeleton = Skeleton()
```

The skeleton bound to this mesh.

### boundingBox

```swift title="Declaration"
public var boundingBox: Box3?
```

The bounding box of the skinned mesh, computed on demand.

### boundingSphere

```swift title="Declaration"
public var boundingSphere: Sphere?
```

The bounding sphere of the skinned mesh, computed on demand.

### boundsBoundingBox

```swift title="Declaration"
open override var boundsBoundingBox: Box3?
```

### boundsBoundingSphere

```swift title="Declaration"
open override var boundsBoundingSphere: Sphere?
```

## Methods

### computeBoundingBox

```swift title="Declaration"
public func computeBoundingBox()
```

Computes the bounding box of the skinned mesh.

### computeBoundingSphere

```swift title="Declaration"
public func computeBoundingSphere()
```

Computes the bounding sphere of the skinned mesh.

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection],
) -> Bool
```

### getVertexPosition

```swift title="Declaration"
open override func getVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

### bind

```swift title="Declaration"
public func bind(_ skeleton: Skeleton, _ bindMatrix: Matrix4? = nil)
```

Binds the given skeleton to the skinned mesh.

### pose

```swift title="Declaration"
public func pose()
```

Sets the skinned mesh to the bind pose.

### normalizeSkinWeights

```swift title="Declaration"
public func normalizeSkinWeights()
```

Normalizes the skin weights stored in the geometry.

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### applyBoneTransform

```swift title="Declaration"
public func applyBoneTransform(_ index: Int, _ target: inout Vector3) -> Vector3
```

Applies the bone transform at the given vertex index to a vector.

### applyBoneTransform (2)

```swift title="Declaration"
public func applyBoneTransform(_ index: Int, _ target: inout Vector4) -> Vector4
```

Applies the bone transform at the given vertex index to a homogeneous vector.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Defined in `Sources/ThreeObjects/Meshes/SkinnedMesh.swift` and module `ThreeObjects`.

