---
title: "BufferGeometry"
sidebar_label: "BufferGeometry"
description: "A representation of mesh, line, or point geometry."
---

```swift title="Declaration"
open class BufferGeometry: EventDispatcher
```

A representation of mesh, line, or point geometry.

Includes vertex positions, face indices, normals, colors, UVs, and custom
attributes within buffers, reducing the cost of passing all this data to the GPU.

```js
const geometry = new THREE.BufferGeometry();
const vertices = new Float32Array( [
  -1.0, -1.0, 1.0,
   1.0, -1.0, 1.0,
   1.0,  1.0, 1.0
] );
geometry.setAttribute( 'position', new THREE.BufferAttribute( vertices, 3 ) );
```

```swift
let geometry = BufferGeometry()
let vertices: [Float] = [
    -1.0, -1.0, 1.0,
     1.0, -1.0, 1.0,
     1.0,  1.0, 1.0
]
geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
```

## Nested Types

### Face

```swift title="Declaration"
public struct Face: Sendable, RaycastFace
```

A face recorded on a raycast intersection.

#### Initializers

##### init

```swift title="Declaration"
public init(a: Int, b: Int, c: Int, normal: Vector3 = Vector3(), materialIndex: Int = 0)
```

#### Properties

##### a

```swift title="Declaration"
public var a: Int
```

The index of the first vertex.

##### b

```swift title="Declaration"
public var b: Int
```

The index of the second vertex.

##### c

```swift title="Declaration"
public var c: Int
```

The index of the third vertex.

##### normal

```swift title="Declaration"
public var normal: Vector3
```

The face normal.

##### materialIndex

```swift title="Declaration"
public var materialIndex: Int
```

The material array index of the face's group.

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The ID of the geometry.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the geometry.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the geometry.

### type

```swift title="Declaration"
public var type: String = "BufferGeometry"
```

The type used for serialization and type detection.

### index

```swift title="Declaration"
public var index: BufferAttribute?
```

The index attribute, or `nil` when the geometry is non-indexed.

### indirect

```swift title="Declaration"
public var indirect: BufferAttribute?
```

A storage buffer attribute that defines indirect draw calls.

### indirectOffset

```swift title="Declaration"
public var indirectOffset: Int = 0
```

The byte offset into the indirect drawing buffer. The default is `0`.

### attributes

```swift title="Declaration"
public var attributes: [String: any GeometryAttribute] = [:]
```

The attributes of this geometry keyed by attribute name.

### morphAttributes

```swift title="Declaration"
public var morphAttributes: [String: [any GeometryAttribute]] = [:]
```

The morph targets of the geometry keyed by attribute name.

### morphTargetsRelative

```swift title="Declaration"
public var morphTargetsRelative: Bool = false
```

Whether morph target data are treated as relative offsets.

### groups

```swift title="Declaration"
public var groups: [GeometryGroup] = []
```

The draw groups that split the geometry across multiple materials.

### boundingBox

```swift title="Declaration"
public var boundingBox: Box3?
```

The bounding box, computed on demand by `computeBoundingBox()`.

### boundingSphere

```swift title="Declaration"
public var boundingSphere: Sphere?
```

The bounding sphere, computed on demand by `computeBoundingSphere()`.

### drawRange

```swift title="Declaration"
public var drawRange: DrawRange = DrawRange()
```

The part of the geometry to render.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Custom data about the geometry.

## Methods

### getIndex

```swift title="Declaration"
public func getIndex() -> BufferAttribute?
```

Returns the index of this geometry.

### setIndex

```swift title="Declaration"
public func setIndex(_ index: BufferAttribute?) -> Self
```

Sets a buffer attribute as the index of this geometry.

### setIndex (2)

```swift title="Declaration"
public func setIndex(_ index: [Int]) -> Self
```

Creates an index attribute from integer indices, choosing 16-bit or 32-bit storage.

### setIndirect

```swift title="Declaration"
public func setIndirect(_ indirect: BufferAttribute?, _ indirectOffset: Int = 0) -> Self
```

Sets the indirect draw attribute and its byte offset.

### getIndirect

```swift title="Declaration"
public func getIndirect() -> BufferAttribute?
```

Returns the indirect draw attribute of this geometry.

### getAttribute

```swift title="Declaration"
public func getAttribute(_ name: String) -> (any GeometryAttribute)?
```

Returns the buffer attribute for the given name.

### setAttribute

```swift title="Declaration"
public func setAttribute(_ name: String, _ attribute: any GeometryAttribute) -> Self
```

Sets the given attribute for the given name.

### deleteAttribute

```swift title="Declaration"
public func deleteAttribute(_ name: String) -> Self
```

Deletes the attribute for the given name.

### hasAttribute

```swift title="Declaration"
public func hasAttribute(_ name: String) -> Bool
```

Returns `true` if this geometry has an attribute for the given name.

### addGroup

```swift title="Declaration"
public func addGroup(_ start: Int, _ count: Int, _ materialIndex: Int = 0)
```

Adds a group to this geometry.

### clearGroups

```swift title="Declaration"
public func clearGroups()
```

Clears all groups.

### setDrawRange

```swift title="Declaration"
public func setDrawRange(_ start: Int, _ count: Float)
```

Sets the draw range for this geometry.

### setDrawRange (2)

```swift title="Declaration"
public func setDrawRange(_ start: Float, _ count: Float)
```

Sets the draw range for this geometry from numeric values.

### applyMatrix4

```swift title="Declaration"
public func applyMatrix4(_ matrix: Matrix4) -> Self
```

Applies the given 4x4 transformation matrix to the geometry.

### applyQuaternion

```swift title="Declaration"
public func applyQuaternion(_ q: Quaternion) -> Self
```

Applies the rotation represented by the quaternion to the geometry.

### rotateX

```swift title="Declaration"
public func rotateX(_ angle: Float) -> Self
```

Rotates the geometry about the X axis.

### rotateY

```swift title="Declaration"
public func rotateY(_ angle: Float) -> Self
```

Rotates the geometry about the Y axis.

### rotateZ

```swift title="Declaration"
public func rotateZ(_ angle: Float) -> Self
```

Rotates the geometry about the Z axis.

### translate

```swift title="Declaration"
public func translate(_ x: Float, _ y: Float, _ z: Float) -> Self
```

Translates the geometry.

### scale

```swift title="Declaration"
public func scale(_ x: Float, _ y: Float, _ z: Float) -> Self
```

Scales the geometry.

### lookAt

```swift title="Declaration"
public func lookAt(_ vector: Vector3) -> Self
```

Rotates the geometry to face a point in 3D space.

### center

```swift title="Declaration"
public func center() -> Self
```

Centers the geometry based on its bounding box.

### setFromPoints

```swift title="Declaration"
public func setFromPoints(_ points: [Vector3]) -> Self
```

Defines a geometry by creating or updating a `position` attribute from points.

### computeBoundingBox

```swift title="Declaration"
public func computeBoundingBox()
```

Computes the bounding box of the geometry and updates `boundingBox`.

### computeBoundingSphere

```swift title="Declaration"
public func computeBoundingSphere()
```

Computes the bounding sphere of the geometry and updates `boundingSphere`.

### computeTangents

```swift title="Declaration"
public func computeTangents()
```

Calculates and adds a tangent attribute to this geometry.

### computeVertexNormals

```swift title="Declaration"
public func computeVertexNormals()
```

Computes vertex normals for the geometry.

### normalizeNormals

```swift title="Declaration"
public func normalizeNormals()
```

Normalizes every normal vector in the geometry to unit length.

### toNonIndexed

```swift title="Declaration"
public func toNonIndexed() -> BufferGeometry
```

Returns a non-indexed copy of this geometry. Returns `self` when already non-indexed.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the geometry into a JSON-compatible dictionary.

### clone

```swift title="Declaration"
open func clone() -> BufferGeometry
```

Returns a new geometry with copied values from this instance.

### copy

```swift title="Declaration"
open func copy(_ source: BufferGeometry) -> Self
```

Copies the values of the given geometry to this instance.

### equals

```swift title="Declaration"
public func equals(_ geometry: BufferGeometry) -> Bool
```

Returns `true` if the given geometry has the same attributes, index, groups,
morph targets, draw range, and bounds as this geometry.

### raycast

```swift title="Declaration"
public func raycast(
    _ raycaster: Raycaster,
    _ object: Object3D,
    _ intersects: inout [Raycaster.Intersection]
)
```

Raycasts the geometry using the object's world matrix.

Intersections are appended to `intersects` with the hit face, interpolated
UVs and normals when those attributes are present.

### raycast (2)

```swift title="Declaration"
public func raycast(_ raycaster: Raycaster, _ object: Object3D) -> [Raycaster.Intersection]
```

Raycasts the geometry and returns the intersections.

### dispose

```swift title="Declaration"
public func dispose()
```

Frees the GPU-related resources allocated by this instance.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(name: String) -> (any GeometryAttribute)?
```

Reads or writes an attribute by name.

Defined in `Sources/ThreeGeometries/BufferGeometry.swift` and module `ThreeGeometries`.

