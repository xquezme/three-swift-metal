---
title: "Raycaster"
sidebar_label: "Raycaster"
description: "A helper for raycasting against scene objects."
---

```swift title="Declaration"
public final class Raycaster
```

A helper for raycasting against scene objects.

```js
const raycaster = new THREE.Raycaster( origin, direction, 0, Infinity );
const hits = raycaster.intersectObjects( objects );
```

```swift
let raycaster = Raycaster(Vector3(), Vector3(0, 0, -1), 0, .infinity)
let hits = raycaster.intersectObjects(objects)
```

## Nested Types

### Intersection

```swift title="Declaration"
public struct Intersection: Sendable
```

The intersection information returned by raycast methods.

```js
const hit = intersections[ 0 ];
console.log( hit.distance, hit.object );
```

```swift
let hit = intersections[0]
print(hit.distance, hit.object as Any)
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    distance: Float = 0,
    point: Vector3 = Vector3(),
    object: Object3D? = nil
)
```

#### Properties

##### distance

```swift title="Declaration"
public var distance: Float
```

The distance from the ray origin to the intersection point.

##### distanceToRay

```swift title="Declaration"
public var distanceToRay: Float?
```

The distance to the nearest point on the ray, when provided.

##### point

```swift title="Declaration"
public var point: Vector3
```

The intersection point in world coordinates.

##### face

```swift title="Declaration"
public var face: (any RaycastFace)?
```

The intersected face, when provided.

##### faceIndex

```swift title="Declaration"
public var faceIndex: Int?
```

The index of the intersected face, when provided.

##### object

```swift title="Declaration"
public var object: Object3D?
```

The object that was intersected.

##### uv

```swift title="Declaration"
public var uv: Vector2?
```

The first UV coordinate at the intersection point.

##### uv1

```swift title="Declaration"
public var uv1: Vector2?
```

The second UV coordinate at the intersection point.

##### normal

```swift title="Declaration"
public var normal: Vector3?
```

The interpolated normal at the intersection point.

##### barycoord

```swift title="Declaration"
public var barycoord: Vector3?
```

The barycentric coordinates of the intersection point, when provided.

##### index

```swift title="Declaration"
public var index: Int?
```

The vertex or segment index of the intersection, when provided.

##### instanceId

```swift title="Declaration"
public var instanceId: Int?
```

The instance index for instanced objects.

##### batchId

```swift title="Declaration"
public var batchId: Int?
```

The batch index for batched objects.

### Params

```swift title="Declaration"
public struct Params: Sendable
```

Configuration for raycasting different object types.

```js
raycaster.params.Points.threshold = 0.5;
```

```swift
raycaster.params.Points.threshold = 0.5
```

#### Nested Types

##### Empty

```swift title="Declaration"
public struct Empty: Sendable
```

###### Initializers

###### init

```swift title="Declaration"
public init()
```

##### Threshold

```swift title="Declaration"
public struct Threshold: Sendable
```

###### Initializers

###### init

```swift title="Declaration"
public init(threshold: Float = 1)
```

###### Properties

###### threshold

```swift title="Declaration"
public var threshold: Float
```

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### Mesh

```swift title="Declaration"
public var Mesh = Empty()
```

##### Line

```swift title="Declaration"
public var Line = Threshold(threshold: 1)
```

##### LOD

```swift title="Declaration"
public var LOD = Empty()
```

##### Points

```swift title="Declaration"
public var Points = Threshold(threshold: 1)
```

##### Sprite

```swift title="Declaration"
public var Sprite = Empty()
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ origin: Vector3 = Vector3(),
    _ direction: Vector3 = Vector3(0, 0, -1),
    _ near: Float = 0,
    _ far: Float = .infinity
)
```

## Properties

### ray

```swift title="Declaration"
public var ray: Ray
```

The ray used for raycasting.

### near

```swift title="Declaration"
public var near: Float
```

All results returned are further away than `near`.

### far

```swift title="Declaration"
public var far: Float
```

All results returned are closer than `far`.

### camera

```swift title="Declaration"
public var camera: (any RaycasterCamera)?
```

The camera used for view-dependent raycasting.

### layers

```swift title="Declaration"
public var layers: Layers = Layers()
```

Layers used to filter objects during intersection tests.

### params

```swift title="Declaration"
public var params: Params = Params()
```

Parameters configuring raycasting for different object types.

## Methods

### set

```swift title="Declaration"
public func set(_ origin: Vector3, _ direction: Vector3)
```

Updates the ray origin and direction.

### setFromCamera

```swift title="Declaration"
public func setFromCamera(_ coords: Vector2, _ camera: any RaycasterCamera)
```

Computes a ray from normalized device coordinates and a camera.

### setFromXRController

```swift title="Declaration"
public func setFromXRController(_ controller: any RaycasterXRController) -> Self
```

Computes a ray from an XR controller pose.

### intersectObject

```swift title="Declaration"
public func intersectObject(
    _ object: Object3D,
    recursive: Bool = true,
    intersects: [Intersection] = []
) -> [Intersection]
```

Intersects the ray with an object and optionally its descendants.

### intersectObjects

```swift title="Declaration"
public func intersectObjects(
    _ objects: [Object3D],
    recursive: Bool = true,
    intersects: [Intersection] = []
) -> [Intersection]
```

Intersects the ray with the given objects and optionally their descendants.

Defined in `Sources/ThreeCore/Raycaster.swift` and module `ThreeCore`.

