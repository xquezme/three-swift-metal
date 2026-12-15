---
title: "Points"
sidebar_label: "Points"
description: "A point cloud."
---

```swift title="Declaration"
open class Points: Object3D
```

A point cloud.

```js
const geometry = new THREE.BufferGeometry();
geometry.setAttribute( 'position', new THREE.Float32BufferAttribute( vertices, 3 ) );
const material = new THREE.PointsMaterial( { color: 0xff0000 } );
const points = new THREE.Points( geometry, material );
```

```swift
let geometry = BufferGeometry()
geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
let material = PointsMaterial(parameters: .init(color: 0xff0000))
let points = Points(geometry, material)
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
    _ material: Material = PointsMaterial(),
)
```

Creates a point cloud with the given geometry and material.

### init (3)

```swift title="Declaration"
public convenience init(_ geometry: BufferGeometry, _ materials: [Material])
```

Creates a point cloud with the given geometry and material array.

## Properties

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry = BufferGeometry()
```

The points geometry.

### material

```swift title="Declaration"
public var material: Material = PointsMaterial()
```

The points material.

### materialArray

```swift title="Declaration"
public var materialArray: [Material]?
```

The points materials used for grouped geometry, or `nil` for a single material.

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

### intersectsFrustum

```swift title="Declaration"
open override func intersectsFrustum(_ frustum: Any) -> Bool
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

Defined in `Sources/ThreeObjects/Lines/Points.swift` and module `ThreeObjects`.

