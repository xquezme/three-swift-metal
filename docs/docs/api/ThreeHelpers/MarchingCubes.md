---
title: "MarchingCubes"
sidebar_label: "MarchingCubes"
description: "A marching-cubes metaball surface mesh."
---

```swift title="Declaration"
public final class MarchingCubes: Mesh
```

A marching-cubes metaball surface mesh.

```js
const cubes = new MarchingCubes( 28, material );
cubes.addBall( 0.5, 0.5, 0.5, 0.5, 12 );
```

```swift
let cubes = MarchingCubes(resolution: 28, material: material)
cubes.addBall(ballx: 0.5, bally: 0.5, ballz: 0.5, strength: 0.5, subtract: 12)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(
    resolution: Int,
    material: Material = MeshStandardMaterial(),
    enableUvs: Bool = false,
    enableColors: Bool = false,
    maxPolyCount: Int = 10000,
)
```

Creates a marching cubes mesh with a resolution and material.

## Properties

### isMarchingCubes

```swift title="Declaration"
public let isMarchingCubes: Bool = true
```

Whether this object is a marching cubes mesh.

### enableUvs

```swift title="Declaration"
public var enableUvs: Bool
```

Whether UV coordinates are generated.

### enableColors

```swift title="Declaration"
public var enableColors: Bool
```

Whether vertex colors are generated.

### isolation

```swift title="Declaration"
public var isolation: CGFloat = 80
```

The surface isolation threshold.

### resolution

```swift title="Declaration"
public var resolution: Int = 0
```

### size

```swift title="Declaration"
public var size: Int = 0
```

### size2

```swift title="Declaration"
public var size2: Int = 0
```

### size3

```swift title="Declaration"
public var size3: Int = 0
```

### halfsize

```swift title="Declaration"
public var halfsize: CGFloat = 0
```

### delta

```swift title="Declaration"
public var delta: CGFloat = 0
```

### yd

```swift title="Declaration"
public var yd: Int = 0
```

### zd

```swift title="Declaration"
public var zd: Int = 0
```

### field

```swift title="Declaration"
public var field: [CGFloat] = []
```

### normalCache

```swift title="Declaration"
public var normalCache: [CGFloat] = []
```

### palette

```swift title="Declaration"
public var palette: [CGFloat] = []
```

### positionArray

```swift title="Declaration"
public var positionArray: [CGFloat] = []
```

### normalArray

```swift title="Declaration"
public var normalArray: [CGFloat] = []
```

### uvArray

```swift title="Declaration"
public var uvArray: [CGFloat] = []
```

### colorArray

```swift title="Declaration"
public var colorArray: [CGFloat] = []
```

### maxPolyCount

```swift title="Declaration"
public var maxPolyCount: Int = 10000
```

## Methods

### initField

```swift title="Declaration"
public func initField(_ resolution: Int)
```

Resets the field and geometry buffers for a resolution.

### addBall

```swift title="Declaration"
public func addBall(
    ballx: CGFloat,
    bally: CGFloat,
    ballz: CGFloat,
    strength: CGFloat,
    subtract: CGFloat = 12,
    colors: Color? = nil,
)
```

Adds a metaball source to the scalar field.

### addBall (2)

```swift title="Declaration"
public func addBall(
    _ ballx: CGFloat,
    _ bally: CGFloat,
    _ ballz: CGFloat,
    _ strength: CGFloat,
    _ subtract: CGFloat = 12,
    colors: Color? = nil,
)
```

Adds a metaball source at unit coordinates.

### addPlaneX

```swift title="Declaration"
public func addPlaneX(strength: CGFloat, subtract: CGFloat)
```

Adds a planar field source along X.

### addPlaneY

```swift title="Declaration"
public func addPlaneY(strength: CGFloat, subtract: CGFloat)
```

Adds a planar field source along Y.

### addPlaneZ

```swift title="Declaration"
public func addPlaneZ(strength: CGFloat, subtract: CGFloat)
```

Adds a planar field source along Z.

### reset

```swift title="Declaration"
public func reset()
```

Clears the scalar field, normals, and palette.

### update

```swift title="Declaration"
public func update()
```

Rebuilds the surface geometry from the current field.

Defined in `Sources/ThreeHelpers/Generators/MarchingCubes.swift` and module `ThreeHelpers`.

