---
title: "InstancedMesh"
sidebar_label: "InstancedMesh"
description: "A mesh that renders many instances of the same geometry and material."
---

```swift title="Declaration"
open class InstancedMesh: Mesh
```

A mesh that renders many instances of the same geometry and material.

```js
const mesh = new THREE.InstancedMesh( geometry, material, 1000 );
mesh.setMatrixAt( 0, matrix );
mesh.instanceMatrix.needsUpdate = true;
```

```swift
let mesh = InstancedMesh(geometry, material, 1000)
mesh.setMatrixAt(0, matrix)
mesh.instanceMatrix.needsUpdate = true
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ geometry: BufferGeometry,
    _ material: Material,
    _ count: Int,
)
```

Creates an instanced mesh with the given geometry, material, and instance count.

### init (3)

```swift title="Declaration"
public convenience init(
    _ geometry: BufferGeometry,
    _ materials: [Material],
    _ count: Int,
)
```

Creates an instanced mesh with the given geometry, material array, and instance count.

## Properties

### instanceMatrix

```swift title="Declaration"
public var instanceMatrix: InstancedBufferAttribute
```

The local transformation matrix of every instance.

### instanceColor

```swift title="Declaration"
public var instanceColor: InstancedBufferAttribute?
```

The color of every instance, or `nil` when no per-instance colors are used.

### morphTexture

```swift title="Declaration"
public var morphTexture: DataTexture?
```

The texture storing per-instance morph target weights, or `nil`.

### boundingBox

```swift title="Declaration"
public var boundingBox: Box3?
```

The bounding box of the instanced mesh, computed on demand.

### boundingSphere

```swift title="Declaration"
public var boundingSphere: Sphere?
```

The bounding sphere of the instanced mesh, computed on demand.

### boundsIsInstancedMesh

```swift title="Declaration"
open override var boundsIsInstancedMesh: Bool
```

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

Computes the bounding box of all instances.

### computeBoundingSphere

```swift title="Declaration"
public func computeBoundingSphere()
```

Computes the bounding sphere of all instances.

### getColorAt

```swift title="Declaration"
public func getColorAt(_ index: Int, _ color: inout Color) -> Color
```

Gets the color of the given instance.

### getColorAt (2)

```swift title="Declaration"
public func getColorAt(_ index: Int) -> Color
```

Gets the color of the given instance.

### getMatrixAt

```swift title="Declaration"
public func getMatrixAt(_ index: Int, _ matrix: inout Matrix4) -> Matrix4
```

Gets the local transformation matrix of the given instance.

### getMatrixAt (2)

```swift title="Declaration"
public func getMatrixAt(_ index: Int) -> Matrix4
```

Gets the local transformation matrix of the given instance.

### getMorphAt

```swift title="Declaration"
public func getMorphAt(_ index: Int, _ object: Mesh)
```

Gets the morph target weights of the given instance into a mesh.

### setColorAt

```swift title="Declaration"
public func setColorAt(_ index: Int, _ color: Color) -> Self
```

Sets the color of the given instance.

### setMatrixAt

```swift title="Declaration"
public func setMatrixAt(_ index: Int, _ matrix: Matrix4) -> Self
```

Sets the local transformation matrix of the given instance.

### setMorphAt

```swift title="Declaration"
public func setMorphAt(_ index: Int, _ object: Mesh) -> Self
```

Sets the morph target weights of the given instance from a mesh.

### updateMorphTargets

```swift title="Declaration"
open override func updateMorphTargets()
```

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection],
) -> Bool
```

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Defined in `Sources/ThreeObjects/Meshes/InstancedMesh.swift` and module `ThreeObjects`.

