---
title: "BatchedMesh"
sidebar_label: "BatchedMesh"
description: "A special version of a mesh with multi draw batch rendering support."
---

```swift title="Declaration"
open class BatchedMesh: Mesh
```

A special version of a mesh with multi draw batch rendering support.

Use this class when rendering a large number of objects with the same material but
different geometries or world transformations. The batch pools vertex and index data
into shared buffers and stores per-instance matrices, colors, and visibility.

```js
const box = new THREE.BoxGeometry( 1, 1, 1 );
const sphere = new THREE.SphereGeometry( 1, 12, 12 );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );

const batchedMesh = new BatchedMesh( 10, 5000, 10000, material );
const boxGeometryId = batchedMesh.addGeometry( box );
const sphereGeometryId = batchedMesh.addGeometry( sphere );

const boxInstancedId = batchedMesh.addInstance( boxGeometryId );
const sphereInstancedId = batchedMesh.addInstance( sphereGeometryId );

batchedMesh.setMatrixAt( boxInstancedId, boxMatrix );
batchedMesh.setMatrixAt( sphereInstancedId, sphereMatrix );

scene.add( batchedMesh );
```

```swift
let box = BoxGeometry(1, 1, 1)
let sphere = SphereGeometry(1, 12, 12)
let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))

let batchedMesh = BatchedMesh(10, 5000, 10000, material)
let boxGeometryId = try batchedMesh.addGeometry(box)
let sphereGeometryId = try batchedMesh.addGeometry(sphere)

let boxInstancedId = try batchedMesh.addInstance(boxGeometryId)
let sphereInstancedId = try batchedMesh.addInstance(sphereGeometryId)

batchedMesh.setMatrixAt(boxInstancedId, boxMatrix)
batchedMesh.setMatrixAt(sphereInstancedId, sphereMatrix)

scene.add(batchedMesh)
```

The first geometry added defines the layout of the batch. All subsequent geometries must
match its index usage and provide attributes with the same item size and normalized value.
Additional attributes on later geometries are ignored.

## Nested Types

### SortItem

```swift title="Declaration"
public struct SortItem: Sendable, Equatable
```

A single entry in the list passed to a custom sort closure.

```js
const item = { start: 0, count: 36, z: 1.5, index: 0 };
```

```swift
let item = BatchedMesh.SortItem(start: 0, count: 36, z: 1.5, index: 0)
```

#### Initializers

##### init

```swift title="Declaration"
public init(start: Int = -1, count: Int = -1, z: Float = -1, index: Int = -1)
```

#### Properties

##### start

```swift title="Declaration"
public var start: Int
```

The first index or vertex of the geometry range.

##### count

```swift title="Declaration"
public var count: Int
```

The number of indices or vertices in the geometry range.

##### z

```swift title="Declaration"
public var z: Float
```

The depth used for sorting relative to the camera.

##### index

```swift title="Declaration"
public var index: Int
```

The instance index.

### DrawFormat

```swift title="Declaration"
public enum DrawFormat: Sendable
```

The format of the draw ranges computed by `updateDrawParameters(_:_:_:_:)`.

#### Enumeration Cases

##### multiDraw

```swift title="Declaration"
case multiDraw
```

One draw range per instance.

##### merged

```swift title="Declaration"
case merged
```

Consecutive identical draw ranges merged into instanced draws.

### GeometryRange

```swift title="Declaration"
public struct GeometryRange: Sendable, Equatable
```

The pooled buffer ranges and draw range assigned to a geometry.

```js
const range = batchedMesh.getGeometryRangeAt( geometryId );
console.log( range.vertexStart, range.start, range.count );
```

```swift
let range = try batchedMesh.getGeometryRangeAt(geometryId)
print(range.vertexStart, range.start, range.count)
```

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### vertexStart

```swift title="Declaration"
public var vertexStart: Int = -1
```

The first vertex in the pooled vertex buffers.

##### vertexCount

```swift title="Declaration"
public var vertexCount: Int = -1
```

The number of vertices used by the geometry.

##### reservedVertexCount

```swift title="Declaration"
public var reservedVertexCount: Int = -1
```

The number of vertices reserved in the pooled vertex buffers.

##### indexStart

```swift title="Declaration"
public var indexStart: Int = -1
```

The first index in the pooled index buffer.

##### indexCount

```swift title="Declaration"
public var indexCount: Int = -1
```

The number of indices used by the geometry.

##### reservedIndexCount

```swift title="Declaration"
public var reservedIndexCount: Int = -1
```

The number of indices reserved in the pooled index buffer.

##### start

```swift title="Declaration"
public var start: Int = -1
```

The first element of the geometry's draw range.

##### count

```swift title="Declaration"
public var count: Int = -1
```

The number of elements in the geometry's draw range.

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates an empty batched mesh. Use `copy(_:recursive:)` or `fromJSON(_:)` to populate it.

### init (2)

```swift title="Declaration"
public convenience init(
    _ maxInstanceCount: Int,
    _ maxVertexCount: Int,
    _ maxIndexCount: Int,
    _ material: Material = MeshBasicMaterial()
)
```

Creates a batched mesh with the given capacities and material.

- Parameters:
  - maxInstanceCount: The maximum number of individual instances.
  - maxVertexCount: The maximum number of vertices used by all unique geometries.
  - maxIndexCount: The maximum number of indices used by all unique geometries.
  - material: The mesh material.

### init (3)

```swift title="Declaration"
public convenience init(
    _ maxInstanceCount: Int,
    _ maxVertexCount: Int,
    _ material: Material = MeshBasicMaterial()
)
```

Creates a batched mesh whose index capacity is twice its vertex capacity.

```js
const batchedMesh = new BatchedMesh( 10, 5000, material );
```

```swift
let batchedMesh = BatchedMesh(10, 5000, material)
```

### init (4)

```swift title="Declaration"
public convenience init(
    _ maxInstanceCount: Int,
    _ maxVertexCount: Int,
    _ maxIndexCount: Int,
    _ materials: [Material]
)
```

Creates a batched mesh with the given capacities and material array.

### init (5)

```swift title="Declaration"
public convenience init(
    _ maxInstanceCount: Int,
    _ maxVertexCount: Int,
    _ materials: [Material]
)
```

Creates a batched mesh with a material array and an index capacity twice its vertex capacity.

## Properties

### perObjectFrustumCulled

```swift title="Declaration"
public var perObjectFrustumCulled: Bool = true
```

Whether the individual instances of the batch are frustum culled.

### sortObjects

```swift title="Declaration"
public var sortObjects: Bool = true
```

Whether the individual instances are sorted before sorting.

When `true`, opaque instances are sorted front to back and transparent instances
are sorted back to front.

### boundingBox

```swift title="Declaration"
public var boundingBox: Box3?
```

The bounding box of the batched mesh, computed on demand.

### boundingSphere

```swift title="Declaration"
public var boundingSphere: Sphere?
```

The bounding sphere of the batched mesh, computed on demand.

### customSort

```swift title="Declaration"
public var customSort: CustomSort?
```

A custom closure that sorts draw items before rendering.

### maxInstanceCount

```swift title="Declaration"
public var maxInstanceCount: Int
```

The maximum number of individual instances that can be stored in the batch.

### maxVertexCount

```swift title="Declaration"
public var maxVertexCount: Int
```

The maximum number of vertices that can be stored in the batch.

### maxIndexCount

```swift title="Declaration"
public var maxIndexCount: Int
```

The maximum number of indices that can be stored in the batch.

### instanceCount

```swift title="Declaration"
public var instanceCount: Int
```

The number of active instances.

### geometryCount

```swift title="Declaration"
public var geometryCount: Int
```

The number of geometry slots allocated so far.

### unusedVertexCount

```swift title="Declaration"
public var unusedVertexCount: Int
```

The number of unused vertices.

### unusedIndexCount

```swift title="Declaration"
public var unusedIndexCount: Int
```

The number of unused indices.

### multiDrawCount

```swift title="Declaration"
public var multiDrawCount: Int
```

The number of multi-draw ranges produced by the latest draw parameter update.

### mergedDrawCount

```swift title="Declaration"
public var mergedDrawCount: Int
```

The number of merged draw ranges produced by the latest draw parameter update.

### multiDrawBytesPerElement

```swift title="Declaration"
public var multiDrawBytesPerElement: Int
```

The index element size used for the latest multi-draw ranges.

### multiDrawStarts

```swift title="Declaration"
public var multiDrawStarts: [Int]
```

The active multi-draw start offsets, in bytes for indexed geometry.

### multiDrawCounts

```swift title="Declaration"
public var multiDrawCounts: [Int]
```

The active multi-draw element counts.

### mergedDrawStarts

```swift title="Declaration"
public var mergedDrawStarts: [Int]
```

The active merged draw start offsets.

### mergedDrawCounts

```swift title="Declaration"
public var mergedDrawCounts: [Int]
```

The active merged draw element counts.

### mergedDrawInstanceCounts

```swift title="Declaration"
public var mergedDrawInstanceCounts: [Int]
```

The number of instances grouped into each merged draw range.

### indirectInstanceIds

```swift title="Declaration"
public var indirectInstanceIds: [Int]
```

The instance identifiers stored in the indirect texture for each multi-draw range.

### boundsIsBatchedMesh

```swift title="Declaration"
open override var boundsIsBatchedMesh: Bool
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

### validateInstanceId

```swift title="Declaration"
public func validateInstanceId(_ instanceId: Int) throws
```

Validates that an instance identifier is in range and active.

```js
batchedMesh.validateInstanceId( instanceId );
```

```swift
try batchedMesh.validateInstanceId(instanceId)
```

### validateGeometryId

```swift title="Declaration"
public func validateGeometryId(_ geometryId: Int) throws
```

Validates that a geometry identifier is in range and active.

```js
batchedMesh.validateGeometryId( geometryId );
```

```swift
try batchedMesh.validateGeometryId(geometryId)
```

### setCustomSort

```swift title="Declaration"
public func setCustomSort(_ function: CustomSort?) -> Self
```

Sets a custom sort closure that runs before rendering.

```js
batchedMesh.setCustomSort( ( list, camera ) => list.sort( ( a, b ) => b.z - a.z ) );
```

```swift
batchedMesh.setCustomSort { list, camera in
    list.sort { $0.z > $1.z }
}
```

### computeBoundingBox

```swift title="Declaration"
public func computeBoundingBox()
```

Computes the bounding box of all active instances.

```js
batchedMesh.computeBoundingBox();
console.log( batchedMesh.boundingBox );
```

```swift
batchedMesh.computeBoundingBox()
print(batchedMesh.boundingBox as Any)
```

### computeBoundingSphere

```swift title="Declaration"
public func computeBoundingSphere()
```

Computes the bounding sphere of all active instances.

```js
batchedMesh.computeBoundingSphere();
console.log( batchedMesh.boundingSphere );
```

```swift
batchedMesh.computeBoundingSphere()
print(batchedMesh.boundingSphere as Any)
```

### addInstance

```swift title="Declaration"
public func addInstance(_ geometryId: Int) throws -> Int
```

Adds a new instance using the geometry of the given identifier.

Freed instance identifiers are reused in ascending order before allocating new ones.

```js
const instanceId = batchedMesh.addInstance( geometryId );
```

```swift
let instanceId = try batchedMesh.addInstance(geometryId)
```

### addGeometry

```swift title="Declaration"
public func addGeometry(
    _ geometry: BufferGeometry,
    _ reservedVertexCount: Int = -1,
    _ reservedIndexCount: Int = -1
) throws -> Int
```

Adds a geometry to the batch and returns its geometry identifier.

The first geometry defines the pooled attribute layout and index usage. The optional
reserved counts preallocate space so a larger geometry can replace it later with
`setGeometryAt(_:_:)`.

```js
const geometryId = batchedMesh.addGeometry( geometry );
```

```swift
let geometryId = try batchedMesh.addGeometry(geometry)
```

### setGeometryAt

```swift title="Declaration"
public func setGeometryAt(_ geometryId: Int, _ geometry: BufferGeometry) throws -> Int
```

Replaces the geometry at the given identifier with the provided geometry.

```js
batchedMesh.setGeometryAt( geometryId, geometry );
```

```swift
try batchedMesh.setGeometryAt(geometryId, geometry)
```

### deleteGeometry

```swift title="Declaration"
public func deleteGeometry(_ geometryId: Int) -> Self
```

Deletes the geometry with the given identifier and any instances using it.

Inactive geometry slots are reused by later `addGeometry(_:_:_:)` calls.

```js
batchedMesh.deleteGeometry( geometryId );
```

```swift
batchedMesh.deleteGeometry(geometryId)
```

### deleteInstance

```swift title="Declaration"
public func deleteInstance(_ instanceId: Int) throws -> Self
```

Deletes the instance with the given identifier.

```js
batchedMesh.deleteInstance( instanceId );
```

```swift
try batchedMesh.deleteInstance(instanceId)
```

### optimize

```swift title="Declaration"
public func optimize() -> Self
```

Repacks the active geometries to remove unused reserved space.

```js
batchedMesh.optimize();
```

```swift
batchedMesh.optimize()
```

### getBoundingBoxAt

```swift title="Declaration"
public func getBoundingBoxAt(_ geometryId: Int, _ target: inout Box3) -> Box3?
```

Returns the bounding box of the given geometry.

```js
const box = batchedMesh.getBoundingBoxAt( geometryId, new THREE.Box3() );
```

```swift
var box = Box3()
batchedMesh.getBoundingBoxAt(geometryId, &box)
```

### getBoundingBoxAt (2)

```swift title="Declaration"
public func getBoundingBoxAt(_ geometryId: Int) -> Box3?
```

Returns the bounding box of the given geometry.

### getBoundingSphereAt

```swift title="Declaration"
public func getBoundingSphereAt(_ geometryId: Int, _ target: inout Sphere) -> Sphere?
```

Returns the bounding sphere of the given geometry.

```js
const sphere = batchedMesh.getBoundingSphereAt( geometryId, new THREE.Sphere() );
```

```swift
var sphere = Sphere()
batchedMesh.getBoundingSphereAt(geometryId, &sphere)
```

### getBoundingSphereAt (2)

```swift title="Declaration"
public func getBoundingSphereAt(_ geometryId: Int) -> Sphere?
```

Returns the bounding sphere of the given geometry.

### setMatrixAt

```swift title="Declaration"
public func setMatrixAt(_ instanceId: Int, _ matrix: Matrix4) throws -> Self
```

Sets the local transformation matrix of the given instance.

```js
batchedMesh.setMatrixAt( instanceId, matrix );
```

```swift
try batchedMesh.setMatrixAt(instanceId, matrix)
```

### getMatrixAt

```swift title="Declaration"
public func getMatrixAt(_ instanceId: Int, _ matrix: inout Matrix4) throws -> Matrix4
```

Gets the local transformation matrix of the given instance.

```js
batchedMesh.getMatrixAt( instanceId, matrix );
```

```swift
try batchedMesh.getMatrixAt(instanceId, &matrix)
```

### getMatrixAt (2)

```swift title="Declaration"
public func getMatrixAt(_ instanceId: Int) throws -> Matrix4
```

Gets the local transformation matrix of the given instance.

### setColorAt

```swift title="Declaration"
public func setColorAt(_ instanceId: Int, _ color: Color) throws -> Self
```

Sets the color of the given instance.

The first color write allocates the per-instance color texture, initialized to white.

```js
batchedMesh.setColorAt( instanceId, color );
```

```swift
try batchedMesh.setColorAt(instanceId, color)
```

### setColorAt (2)

```swift title="Declaration"
public func setColorAt(_ instanceId: Int, _ color: Vector4) throws -> Self
```

Sets the color and alpha of the given instance from a vector.

```js
batchedMesh.setColorAt( instanceId, new THREE.Vector4( 1, 0, 0, 0.5 ) );
```

```swift
try batchedMesh.setColorAt(instanceId, Vector4(1, 0, 0, 0.5))
```

### getColorAt

```swift title="Declaration"
public func getColorAt(_ instanceId: Int, _ color: inout Color) throws -> Color
```

Gets the color of the given instance, returning white when no colors are set.

```js
batchedMesh.getColorAt( instanceId, color );
```

```swift
try batchedMesh.getColorAt(instanceId, &color)
```

### getColorAt (2)

```swift title="Declaration"
public func getColorAt(_ instanceId: Int) throws -> Color
```

Gets the color of the given instance.

### getColorAt (3)

```swift title="Declaration"
public func getColorAt(_ instanceId: Int, _ color: inout Vector4) throws -> Vector4
```

Gets the color and alpha of the given instance from a vector.

```js
batchedMesh.getColorAt( instanceId, vector4 );
```

```swift
try batchedMesh.getColorAt(instanceId, &vector4)
```

### setVisibleAt

```swift title="Declaration"
public func setVisibleAt(_ instanceId: Int, _ visible: Bool) throws -> Self
```

Sets the visibility of the given instance.

```js
batchedMesh.setVisibleAt( instanceId, false );
```

```swift
try batchedMesh.setVisibleAt(instanceId, false)
```

### getVisibleAt

```swift title="Declaration"
public func getVisibleAt(_ instanceId: Int) throws -> Bool
```

Gets the visibility of the given instance.

```js
const visible = batchedMesh.getVisibleAt( instanceId );
```

```swift
let visible = try batchedMesh.getVisibleAt(instanceId)
```

### isVisibleAt

```swift title="Declaration"
public func isVisibleAt(_ instanceId: Int) throws -> Bool
```

Gets the visibility of the given instance.

### setGeometryIdAt

```swift title="Declaration"
public func setGeometryIdAt(_ instanceId: Int, _ geometryId: Int) throws -> Self
```

Sets the geometry identifier used by the given instance.

```js
batchedMesh.setGeometryIdAt( instanceId, geometryId );
```

```swift
try batchedMesh.setGeometryIdAt(instanceId, geometryId)
```

### getGeometryIdAt

```swift title="Declaration"
public func getGeometryIdAt(_ instanceId: Int) throws -> Int
```

Gets the geometry identifier used by the given instance.

```js
const geometryId = batchedMesh.getGeometryIdAt( instanceId );
```

```swift
let geometryId = try batchedMesh.getGeometryIdAt(instanceId)
```

### getGeometryRangeAt

```swift title="Declaration"
public func getGeometryRangeAt(_ geometryId: Int) throws -> GeometryRange
```

Gets the pooled buffer ranges and draw range of the given geometry.

```js
const range = batchedMesh.getGeometryRangeAt( geometryId );
```

```swift
let range = try batchedMesh.getGeometryRangeAt(geometryId)
```

### getGeometryRangeAt (2)

```swift title="Declaration"
public func getGeometryRangeAt(_ geometryId: Int, _ target: inout GeometryRange) throws -> GeometryRange
```

Gets the pooled buffer ranges and draw range of the given geometry.

### setInstanceCount

```swift title="Declaration"
public func setInstanceCount(_ maxInstanceCount: Int) throws
```

Resizes the instance capacity and per-instance textures.

Shrinking requires every instance beyond the new capacity to be deleted first.

```js
batchedMesh.setInstanceCount( 10 );
```

```swift
try batchedMesh.setInstanceCount(10)
```

### setGeometrySize

```swift title="Declaration"
public func setGeometrySize(_ maxVertexCount: Int, _ maxIndexCount: Int) throws
```

Resizes the pooled vertex and index buffers to the given capacities.

Shrinking requires the active geometry ranges to fit within the new capacities.

```js
batchedMesh.setGeometrySize( 5000, 10000 );
```

```swift
try batchedMesh.setGeometrySize(5000, 10000)
```

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection]
) -> Bool
```

Casts a ray against the visible active instances.

Intersections carry the batch instance identifier in `batchId` and the batched mesh
in `object`.

```js
raycaster.intersectObject( batchedMesh );
```

```swift
raycaster.intersectObject(batchedMesh)
```

### updateDrawParameters

```swift title="Declaration"
public func updateDrawParameters(
    _ camera: Camera,
    _ geometry: BufferGeometry? = nil,
    _ material: Material? = nil,
    _ drawFormat: DrawFormat = .multiDraw
) -> Self
```

Updates draw ranges for the next draw, including optional per-instance frustum
culling and sorting.

This exposes the batch draw preparation used by the Three.js renderer. The Metal renderer
calls it with the active camera before drawing a `BatchedMesh` and issues one draw per
active multi-draw range with the resolved per-instance transform and color.

```js
batchedMesh._updateDrawParameters( camera, batchedMesh.geometry, material );
```

```swift
batchedMesh.updateDrawParameters(camera)
```

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies values from the given batched mesh.

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the batched geometry and per-instance textures.

```js
batchedMesh.dispose();
```

```swift
batchedMesh.dispose()
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

Serializes the batched mesh into the object JSON format.

```js
const json = batchedMesh.toJSON();
```

```swift
let json = batchedMesh.toJSON()
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Serializes the batched mesh into the given metadata context.

### fromJSON

```swift title="Declaration"
public func fromJSON(_ json: [String: Any]) -> Self
```

Restores batched mesh state from serialized JSON.

Accepts either a top-level `toJSON()` result or its `"object"` dictionary. The pooled
geometry buffers, ranges, instance state, matrices, colors, and bounds are restored.

```js
const object = new THREE.ObjectLoader().parse( json );
```

```swift
batchedMesh.fromJSON(json)
```

## Type Aliases

### CustomSort

```swift title="Declaration"
public typealias CustomSort = @MainActor (inout [SortItem], Camera) -> Void
```

A closure that sorts batch draw items before rendering.

```js
batchedMesh.setCustomSort( ( list, camera ) => {
  list.sort( ( a, b ) => a.z - b.z );
} );
```

```swift
batchedMesh.setCustomSort { list, camera in
    list.sort { $0.z < $1.z }
}
```

Defined in `Sources/ThreeObjects/BatchedMesh.swift` and module `ThreeObjects`.

