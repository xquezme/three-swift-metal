---
title: "ExtrudeGeometry"
sidebar_label: "ExtrudeGeometry"
description: "Creates extruded geometry from a path shape."
---

```swift title="Declaration"
public final class ExtrudeGeometry: BufferGeometry
```

Creates extruded geometry from a path shape.

```js
const length = 12, width = 8;

const shape = new THREE.Shape();
shape.moveTo( 0, 0 );
shape.lineTo( 0, width );
shape.lineTo( length, width );
shape.lineTo( length, 0 );
shape.lineTo( 0, 0 );

const geometry = new THREE.ExtrudeGeometry( shape );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let length: Float = 12
let width: Float = 8

let shape = Shape()
shape.moveTo(0, 0)
shape.lineTo(0, width)
shape.lineTo(length, width)
shape.lineTo(length, 0)
shape.lineTo(0, 0)

let geometry = ExtrudeGeometry(shape)
geometry.computeBoundingBox()
```

## Nested Types

### UVGenerator

```swift title="Declaration"
public protocol UVGenerator
```

Generates UV coordinates for extruded cap and side faces.

#### Methods

##### generateTopUV

```swift title="Declaration"
func generateTopUV(
    _ geometry: BufferGeometry,
    _ vertices: [Float],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int
) -> [Vector2]
```

Returns the UV coordinates for the three vertices of a cap face.

##### generateSideWallUV

```swift title="Declaration"
func generateSideWallUV(
    _ geometry: BufferGeometry,
    _ vertices: [Float],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
    _ indexD: Int
) -> [Vector2]
```

Returns the UV coordinates for the four corners of a side-wall face.

### Options

```swift title="Declaration"
public struct Options
```

The settings used to extrude a shape.

#### Initializers

##### init

```swift title="Declaration"
public init(
    curveSegments: Float = 12,
    steps: Float = 1,
    depth: Float = 1,
    bevelEnabled: Bool = true,
    bevelThickness: Float = 0.2,
    bevelSize: Float? = nil,
    bevelOffset: Float = 0,
    bevelSegments: Float = 3,
    extrudePath: Curve<Vector3>? = nil,
    UVGenerator: (any UVGenerator)? = nil
)
```

#### Properties

##### curveSegments

```swift title="Declaration"
public var curveSegments: Float
```

The number of curve segments used to sample each shape.

##### steps

```swift title="Declaration"
public var steps: Float
```

The number of steps along the extrusion depth or path.

##### depth

```swift title="Declaration"
public var depth: Float
```

The depth to extrude the shape when no extrude path is set.

##### bevelEnabled

```swift title="Declaration"
public var bevelEnabled: Bool
```

Whether beveling is enabled.

##### bevelThickness

```swift title="Declaration"
public var bevelThickness: Float
```

How deep the bevel extends into the shape.

##### bevelSize

```swift title="Declaration"
public var bevelSize: Float
```

How far the bevel extends from the shape outline.

##### bevelOffset

```swift title="Declaration"
public var bevelOffset: Float
```

How far from the shape outline the bevel starts.

##### bevelSegments

```swift title="Declaration"
public var bevelSegments: Float
```

The number of bevel layers.

##### extrudePath

```swift title="Declaration"
public var extrudePath: Curve<Vector3>?
```

An optional 3D path along which the shape is extruded.

##### UVGenerator

```swift title="Declaration"
public var UVGenerator: (any UVGenerator)?
```

A custom UV generator. When `nil`, `WorldUVGenerator` is used.

### Parameters

```swift title="Declaration"
public struct Parameters
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(shapes: [Shape], options: Options = Options())
```

#### Properties

##### shapes

```swift title="Declaration"
public var shapes: [Shape]
```

The shapes used to generate the geometry.

##### options

```swift title="Declaration"
public var options: Options
```

The extrusion settings used to generate the geometry.

## Initializers

### init

```swift title="Declaration"
public init(_ shapes: [Shape]? = nil, _ options: Options = Options())
```

Creates an extrude geometry from an array of shapes.

### init (2)

```swift title="Declaration"
public convenience init(_ shape: Shape, _ options: Options = Options())
```

Creates an extrude geometry from a single shape.

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> ExtrudeGeometry
```

Defined in `Sources/ThreeGeometries/ExtrudeGeometry.swift` and module `ThreeGeometries`.

