---
title: "Object3D"
sidebar_label: "Object3D"
description: "The base class for most objects in a 3D scene."
---

```swift title="Declaration"
open class Object3D: EventDispatcher
```

The base class for most objects in a 3D scene.

```js
const object = new THREE.Object3D();
object.position.set( 1, 2, 3 );
object.add( new THREE.Object3D() );
```

```swift
let object = Object3D()
object.position.set(1, 2, 3)
object.add(Object3D())
```

## Initializers

### init

```swift title="Declaration"
public required override init()
```

## Properties

### DEFAULT_UP

```swift title="Declaration"
public static var DEFAULT_UP = Vector3(0, 1, 0)
```

The default up direction for newly created objects.

### DEFAULT_MATRIX_AUTO_UPDATE

```swift title="Declaration"
public static var DEFAULT_MATRIX_AUTO_UPDATE = true
```

The default setting for `matrixAutoUpdate` on newly created objects.

### DEFAULT_MATRIX_WORLD_AUTO_UPDATE

```swift title="Declaration"
public static var DEFAULT_MATRIX_WORLD_AUTO_UPDATE = true
```

The default setting for `matrixWorldAutoUpdate` on newly created objects.

### id

```swift title="Declaration"
public let id: Int
```

The ID of the 3D object.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the 3D object.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the 3D object.

### type

```swift title="Declaration"
public var type: String = "Object3D"
```

The type used for serialization and type detection.

### parent

```swift title="Declaration"
public weak var parent: Object3D?
```

A reference to the parent object.

### children

```swift title="Declaration"
public var children: [Object3D] = []
```

The child objects of this instance.

### up

```swift title="Declaration"
public var up: Vector3
```

The up direction used by `lookAt`.

### position

```swift title="Declaration"
public var position: Vector3 = Vector3()
```

The object's local position.

### rotation

```swift title="Declaration"
public var rotation: Euler
```

The object's local rotation as Euler angles, in radians.

### quaternion

```swift title="Declaration"
public var quaternion: Quaternion
```

The object's local rotation as a quaternion.

### scale

```swift title="Declaration"
public var scale: Vector3 = Vector3(1, 1, 1)
```

The object's local scale.

### modelViewMatrix

```swift title="Declaration"
public var modelViewMatrix: Matrix4 = Matrix4()
```

The object's model-view matrix.

### normalMatrix

```swift title="Declaration"
public var normalMatrix: Matrix3 = Matrix3()
```

The object's normal matrix.

### matrix

```swift title="Declaration"
public var matrix: Matrix4 = Matrix4()
```

The object's local transformation matrix.

### matrixWorld

```swift title="Declaration"
public var matrixWorld: Matrix4 = Matrix4()
```

The object's world transformation matrix.

### matrixAutoUpdate

```swift title="Declaration"
public var matrixAutoUpdate: Bool
```

Whether the engine recomputes the local matrix each frame.

### matrixWorldAutoUpdate

```swift title="Declaration"
public var matrixWorldAutoUpdate: Bool
```

Whether the engine recomputes the world matrix each frame.

### matrixWorldNeedsUpdate

```swift title="Declaration"
public var matrixWorldNeedsUpdate: Bool = false
```

Whether the world matrix needs recomputing.

### layers

```swift title="Declaration"
public var layers: Layers = Layers()
```

The layer membership of the 3D object.

### visible

```swift title="Declaration"
public var visible: Bool = true
```

Whether the object is rendered.

### castShadow

```swift title="Declaration"
public var castShadow: Bool = false
```

Whether the object is rendered into shadow maps.

### receiveShadow

```swift title="Declaration"
public var receiveShadow: Bool = false
```

Whether the object receives shadows.

### frustumCulled

```swift title="Declaration"
public var frustumCulled: Bool = true
```

Whether the object participates in frustum culling.

### renderOrder

```swift title="Declaration"
public var renderOrder: Int = 0
```

The rendering order override for this object.

### animations

```swift title="Declaration"
public var animations: [Any] = []
```

The animation clips associated with the object.

### customDepthMaterial

```swift title="Declaration"
public var customDepthMaterial: AnyObject?
```

A custom depth material used for shadows.

### customDistanceMaterial

```swift title="Declaration"
public var customDistanceMaterial: AnyObject?
```

A custom distance material used for point-light shadows.

### static

```swift title="Declaration"
public var `static`: Bool = false
```

Whether the object is treated as static by the renderer.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Custom data stored on the object.

### pivot

```swift title="Declaration"
public var pivot: Vector3?
```

The pivot point for rotation and scale transformations.

### usesInvertedLookAt

```swift title="Declaration"
open var usesInvertedLookAt: Bool
```

Hook used by cameras and lights to invert the `lookAt` orientation.

### boundsIsMesh

```swift title="Declaration"
open var boundsIsMesh: Bool
```

Whether this object is a mesh when consumed as an object bounds source.

### boundsIsInstancedMesh

```swift title="Declaration"
open var boundsIsInstancedMesh: Bool
```

Whether this object is an instanced mesh when consumed as an object bounds source.

### boundsIsBatchedMesh

```swift title="Declaration"
open var boundsIsBatchedMesh: Bool
```

Whether this object is a batched mesh when consumed as an object bounds source.

### boundsChildren

```swift title="Declaration"
open var boundsChildren: [any Object3DBoundsSource]
```

The children of this object exposed as object bounds sources.

### boundsBoundingBox

```swift title="Declaration"
open var boundsBoundingBox: Box3?
```

The object-level bounding box used for bounds calculations, if any.

### boundsGeometryBoundingBox

```swift title="Declaration"
open var boundsGeometryBoundingBox: Box3?
```

The geometry-level bounding box used for bounds calculations, if any.

### boundsBoundingSphere

```swift title="Declaration"
open var boundsBoundingSphere: Sphere?
```

The object-level bounding sphere used for frustum tests, if any.

### boundsGeometryBoundingSphere

```swift title="Declaration"
open var boundsGeometryBoundingSphere: Sphere?
```

The geometry-level bounding sphere used for frustum tests, if any.

### boundsPositionAttribute

```swift title="Declaration"
open var boundsPositionAttribute: (any BufferAttributeReadable)?
```

The position attribute used for precise bounds calculations, if any.

### onBeforeShadow

```swift title="Declaration"
public var onBeforeShadow: ((Any?, Object3D, Any?, Any?, Any?, Any?, Any?) -> Void)?
```

Called before the object is rendered to a shadow map.

### onAfterShadow

```swift title="Declaration"
public var onAfterShadow: ((Any?, Object3D, Any?, Any?, Any?, Any?, Any?) -> Void)?
```

Called after the object is rendered to a shadow map.

### onBeforeRender

```swift title="Declaration"
public var onBeforeRender: ((Any?, Object3D?, Any?, Any?, Any?, Any?) -> Void)?
```

Called before the object is rendered.

### onAfterRender

```swift title="Declaration"
public var onAfterRender: ((Any?, Object3D?, Any?, Any?, Any?, Any?) -> Void)?
```

Called after the object is rendered.

## Methods

### updateBoundsWorldMatrix

```swift title="Declaration"
open func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool)
```

Updates world matrices for bounds calculations.

### boundsVertexPosition

```swift title="Declaration"
open func boundsVertexPosition(_ index: Int, _ target: inout Vector3) -> Vector3
```

Reads a vertex position for precise bounds calculations.

### applyMatrix4

```swift title="Declaration"
public func applyMatrix4(_ matrix: Matrix4)
```

Applies the given transformation matrix and updates position, rotation, and scale.

### applyQuaternion

```swift title="Declaration"
public func applyQuaternion(_ q: Quaternion) -> Self
```

Applies a quaternion rotation to the object.

### setRotationFromAxisAngle

```swift title="Declaration"
public func setRotationFromAxisAngle(_ axis: Vector3, _ angle: CGFloat)
```

Sets the rotation from an axis and angle.

### setRotationFromEuler

```swift title="Declaration"
public func setRotationFromEuler(_ euler: Euler)
```

Sets the rotation from Euler angles.

### setRotationFromMatrix

```swift title="Declaration"
public func setRotationFromMatrix(_ m: Matrix4)
```

Sets the rotation from an unscaled rotation matrix.

### setRotationFromQuaternion

```swift title="Declaration"
public func setRotationFromQuaternion(_ q: Quaternion)
```

Sets the rotation from a normalized quaternion.

### rotateOnAxis

```swift title="Declaration"
public func rotateOnAxis(_ axis: Vector3, _ angle: CGFloat) -> Self
```

Rotates the object along an axis in local space.

### rotateOnWorldAxis

```swift title="Declaration"
public func rotateOnWorldAxis(_ axis: Vector3, _ angle: CGFloat) -> Self
```

Rotates the object along an axis in world space.

### rotateX

```swift title="Declaration"
public func rotateX(_ angle: CGFloat) -> Self
```

Rotates the object around its local X axis.

### rotateY

```swift title="Declaration"
public func rotateY(_ angle: CGFloat) -> Self
```

Rotates the object around its local Y axis.

### rotateZ

```swift title="Declaration"
public func rotateZ(_ angle: CGFloat) -> Self
```

Rotates the object around its local Z axis.

### translateOnAxis

```swift title="Declaration"
public func translateOnAxis(_ axis: Vector3, _ distance: CGFloat) -> Self
```

Translates the object along an axis in local space.

### translateX

```swift title="Declaration"
public func translateX(_ distance: CGFloat) -> Self
```

Translates the object along its local X axis.

### translateY

```swift title="Declaration"
public func translateY(_ distance: CGFloat) -> Self
```

Translates the object along its local Y axis.

### translateZ

```swift title="Declaration"
public func translateZ(_ distance: CGFloat) -> Self
```

Translates the object along its local Z axis.

### localToWorld

```swift title="Declaration"
public func localToWorld(_ vector: inout Vector3) -> Vector3
```

Converts a vector from local space to world space.

### worldToLocal

```swift title="Declaration"
public func worldToLocal(_ vector: inout Vector3) -> Vector3
```

Converts a vector from world space to local space.

### lookAt

```swift title="Declaration"
public func lookAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

Rotates the object to face a point in world space.

### lookAt (2)

```swift title="Declaration"
public func lookAt(_ target: Vector3)
```

Rotates the object to face a point in world space.

### add

```swift title="Declaration"
public func add(_ objects: Object3D...) -> Self
```

Adds the given objects as children, removing them from any previous parent.

### remove

```swift title="Declaration"
public func remove(_ objects: Object3D...) -> Self
```

Removes the given objects from the children of this object.

### removeFromParent

```swift title="Declaration"
public func removeFromParent() -> Self
```

Removes this object from its current parent.

### clear

```swift title="Declaration"
public func clear() -> Self
```

Removes all children.

### attach

```swift title="Declaration"
public func attach(_ object: Object3D) -> Self
```

Adds a child while maintaining its world transform.

### getObjectById

```swift title="Declaration"
public func getObjectById(_ id: Int) -> Object3D?
```

Finds the first object with the given ID.

### getObjectByName

```swift title="Declaration"
public func getObjectByName(_ name: String) -> Object3D?
```

Finds the first object with the given name.

### getObjectByProperty

```swift title="Declaration"
public func getObjectByProperty(_ name: String, _ value: Any) -> Object3D?
```

Finds the first object matching a property value.

### getObjectsByProperty

```swift title="Declaration"
public func getObjectsByProperty(_ name: String, _ value: Any) -> [Object3D]
```

Finds all objects matching a property value.

### getObjectsByProperty (2)

```swift title="Declaration"
public func getObjectsByProperty(
    _ name: String,
    _ value: Any,
    _ result: inout [Object3D],
) -> [Object3D]
```

Finds all objects matching a property value, appending to the given result.

### getWorldPosition

```swift title="Declaration"
public func getWorldPosition(_ target: inout Vector3) -> Vector3
```

Returns the object's position in world space.

### getWorldPosition (2)

```swift title="Declaration"
public func getWorldPosition() -> Vector3
```

Returns the object's position in world space.

### getWorldQuaternion

```swift title="Declaration"
public func getWorldQuaternion(_ target: inout Quaternion) -> Quaternion
```

Returns the object's rotation in world space.

### getWorldScale

```swift title="Declaration"
public func getWorldScale(_ target: inout Vector3) -> Vector3
```

Returns the object's scale in world space.

### getWorldDirection

```swift title="Declaration"
open func getWorldDirection(_ target: inout Vector3) -> Vector3
```

Returns the object's look direction in world space.

### raycast

```swift title="Declaration"
open func raycast(_ raycaster: Raycaster, _ intersects: inout [Raycaster.Intersection]) -> Bool
```

Override point for raycasting against this object.

Renderable objects append intersections to `intersects`. Return `false`
to stop recursive traversal of descendants.

### intersectsFrustum

```swift title="Declaration"
open func intersectsFrustum(_ frustum: Any) -> Bool
```

Override point for frustum culling against this object.

### traverse

```swift title="Declaration"
public func traverse(_ callback: (Object3D) -> Void)
```

Executes the callback on this object and all descendants.

### traverseVisible

```swift title="Declaration"
public func traverseVisible(_ callback: (Object3D) -> Void)
```

Executes the callback on this object and all visible descendants.

### traverseAncestors

```swift title="Declaration"
public func traverseAncestors(_ callback: (Object3D) -> Void)
```

Executes the callback on all ancestors of this object.

### updateMatrix

```swift title="Declaration"
public func updateMatrix()
```

Updates the local transformation matrix from position, rotation, and scale.

### updateMatrixWorld

```swift title="Declaration"
open func updateMatrixWorld(_ force: Bool = false)
```

Updates world matrices for this object and its descendants.

### updateWorldMatrix

```swift title="Declaration"
open func updateWorldMatrix(
    _ updateParents: Bool = false,
    _ updateChildren: Bool = false,
    force: Bool = false,
)
```

Updates world matrices with explicit control over ancestors and descendants.

### toJSON

```swift title="Declaration"
open func toJSON() -> [String: Any]
```

Serializes the object into a JSON-compatible dictionary.

### toJSON (2)

```swift title="Declaration"
open func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Serializes the object into the given metadata context.

### clone

```swift title="Declaration"
open func clone(_ recursive: Bool = true) -> Self
```

Returns a new object with copied values from this instance.

### copy

```swift title="Declaration"
open func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Copies values from the given object to this instance.

### dispose

```swift title="Declaration"
open func dispose()
```

Dispatches a `dispose` event for GPU resources associated with this object.

Defined in `Sources/ThreeCore/Core/Object3D.swift` and module `ThreeCore`.

