---
title: "Line"
sidebar_label: "Line"
description: "A continuous line connecting consecutive vertices."
---

```swift title="Declaration"
open class Line: Object3D
```

A continuous line connecting consecutive vertices.

```js
const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
const points = [
  new THREE.Vector3( - 10, 0, 0 ),
  new THREE.Vector3( 0, 10, 0 ),
  new THREE.Vector3( 10, 0, 0 )
];
const geometry = new THREE.BufferGeometry().setFromPoints( points );
const line = new THREE.Line( geometry, material );
scene.add( line );
```

```swift
let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
let points = [
    Vector3(-10, 0, 0),
    Vector3(0, 10, 0),
    Vector3(10, 0, 0),
]
let geometry = BufferGeometry().setFromPoints(points)
let line = Line(geometry, material)
scene.add(line)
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
    _ material: Material = LineBasicMaterial(),
)
```

Creates a line with the given geometry and material.

### init (3)

```swift title="Declaration"
public convenience init(_ geometry: BufferGeometry, _ materials: [Material])
```

Creates a line with the given geometry and material array.

## Properties

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry = BufferGeometry()
```

The line geometry.

### material

```swift title="Declaration"
public var material: Material = LineBasicMaterial()
```

The line material.

### materialArray

```swift title="Declaration"
public var materialArray: [Material]?
```

The line materials used for grouped geometry, or `nil` for a single material.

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

### computeLineDistances

```swift title="Declaration"
public func computeLineDistances() -> Self
```

Computes cumulative distances along the line for dashed line rendering.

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

### updateMorphTargets

```swift title="Declaration"
public func updateMorphTargets()
```

Sets the morph target dictionary and influences from the geometry.

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Defined in `Sources/ThreeObjects/Lines/Line.swift` and module `ThreeObjects`.

