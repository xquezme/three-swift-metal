---
title: "TubeGeometry"
sidebar_label: "TubeGeometry"
description: "Creates a tube that extrudes along a 3D curve."
---

```swift title="Declaration"
public final class TubeGeometry: BufferGeometry
```

Creates a tube that extrudes along a 3D curve.

```js
const path = new THREE.CatmullRomCurve3( [
	new THREE.Vector3( - 1, - 1, 0 ),
	new THREE.Vector3( - 1, 1, 0 ),
	new THREE.Vector3( 1, 1, 0 )
] );
const geometry = new THREE.TubeGeometry( path, 20, 2, 8, false );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let path = CatmullRomCurve3([
    Vector3(-1, -1, 0),
    Vector3(-1, 1, 0),
    Vector3(1, 1, 0),
])
let geometry = TubeGeometry(path, 20, 2, 8, false)
geometry.computeBoundingSphere()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(
    path: Curve<Vector3>,
    tubularSegments: Float = 64,
    radius: Float = 1,
    radialSegments: Float = 8,
    closed: Bool = false
)
```

#### Properties

##### path

```swift title="Declaration"
public var path: Curve<Vector3>
```

The 3D curve defining the path of the tube.

##### tubularSegments

```swift title="Declaration"
public var tubularSegments: Float
```

The number of segments that make up the tube.

##### radius

```swift title="Declaration"
public var radius: Float
```

The radius of the tube.

##### radialSegments

```swift title="Declaration"
public var radialSegments: Float
```

The number of segments that make up the cross-section.

##### closed

```swift title="Declaration"
public var closed: Bool
```

Whether the tube is closed.

## Initializers

### init

```swift title="Declaration"
public init(
    _ path: Curve<Vector3>? = nil,
    _ tubularSegments: Float = 64,
    _ radius: Float = 1,
    _ radialSegments: Float = 8,
    _ closed: Bool = false
)
```

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

### tangents

```swift title="Declaration"
public var tangents: [Vector3]
```

The tangent vectors computed along the path.

### normals

```swift title="Declaration"
public var normals: [Vector3]
```

The normal vectors computed along the path.

### binormals

```swift title="Declaration"
public var binormals: [Vector3]
```

The binormal vectors computed along the path.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> TubeGeometry
```

Defined in `Sources/ThreeGeometries/TubeGeometry.swift` and module `ThreeGeometries`.

