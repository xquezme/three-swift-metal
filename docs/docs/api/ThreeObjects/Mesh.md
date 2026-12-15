---
title: "Mesh"
sidebar_label: "Mesh"
description: "A triangular polygon mesh based object."
---

```swift title="Declaration"
open class Mesh: Object3D
```

A triangular polygon mesh based object.

```js
const geometry = new THREE.BoxGeometry( 1, 1, 1 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let geometry = BoxGeometry(1, 1, 1)
let material = MeshBasicMaterial(parameters: .init(color: 0xffff00))
let mesh = Mesh(geometry, material)
scene.add(mesh)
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
    _ material: Material = MeshBasicMaterial(),
)
```

Creates a mesh with the given geometry and material.

### init (3)

```swift title="Declaration"
public convenience init(_ geometry: BufferGeometry, _ materials: [Material])
```

Creates a mesh with the given geometry and material array.

## Properties

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry = BufferGeometry()
```

The mesh geometry.

### material

```swift title="Declaration"
public var material: Material = MeshBasicMaterial()
```

The mesh material.

### materialArray

```swift title="Declaration"
public var materialArray: [Material]?
```

The mesh materials used for grouped geometry, or `nil` for a single material.

This is the Swift representation of Three.js `material = [ ... ]`.

### morphTargetDictionary

```swift title="Declaration"
public var morphTargetDictionary: [String: Int]?
```

A dictionary mapping morph target names to attribute indices.

### morphTargetInfluences

```swift title="Declaration"
public var morphTargetInfluences: [CGFloat]?
```

The weights applied to the geometry morph targets.

### count

```swift title="Declaration"
public var count: Int = 1
```

The number of instances of this mesh.

### boundsIsMesh

```swift title="Declaration"
open override var boundsIsMesh: Bool
```

### boundsGeometryBoundingBox

```swift title="Declaration"
open override var boundsGeometryBoundingBox: Box3?
```

### boundsGeometryBoundingSphere

```swift title="Declaration"
open override var boundsGeometryBoundingSphere: Sphere?
```

### boundsPositionAttribute

```swift title="Declaration"
open override var boundsPositionAttribute: (any BufferAttributeReadable)?
```

## Methods

### updateMorphTargets

```swift title="Declaration"
public func updateMorphTargets()
```

Sets the morph target dictionary and influences from the geometry.

### getVertexPosition

```swift title="Declaration"
open func getVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

Returns the local-space position of the vertex at the given index,
accounting for the current morph target state.

### intersectsFrustum

```swift title="Declaration"
open override func intersectsFrustum(_ frustum: Any) -> Bool
```

Returns `true` if this mesh intersects the given frustum.

### boundsVertexPosition

```swift title="Declaration"
open override func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection],
) -> Bool
```

Computes the intersections between a cast ray and this mesh.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Defined in `Sources/ThreeObjects/Meshes/Mesh.swift` and module `ThreeObjects`.

