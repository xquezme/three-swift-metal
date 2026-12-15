---
title: "CylinderGeometry"
sidebar_label: "CylinderGeometry"
description: "A geometry for a cylinder."
---

```swift title="Declaration"
open class CylinderGeometry: BufferGeometry
```

A geometry for a cylinder.

```js
const geometry = new THREE.CylinderGeometry( 5, 5, 20, 32 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const cylinder = new THREE.Mesh( geometry, material );
scene.add( cylinder );
```

```swift
let geometry = CylinderGeometry(5, 5, 20, 32)
geometry.computeBoundingBox()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(
    radiusTop: Float = 1,
    radiusBottom: Float = 1,
    height: Float = 1,
    radialSegments: Float = 32,
    heightSegments: Float = 1,
    openEnded: Bool = false,
    thetaStart: Float = 0,
    thetaLength: Float = .pi * 2
)
```

#### Properties

##### radiusTop

```swift title="Declaration"
public var radiusTop: Float
```

##### radiusBottom

```swift title="Declaration"
public var radiusBottom: Float
```

##### height

```swift title="Declaration"
public var height: Float
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Float
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: Float
```

##### openEnded

```swift title="Declaration"
public var openEnded: Bool
```

##### thetaStart

```swift title="Declaration"
public var thetaStart: Float
```

##### thetaLength

```swift title="Declaration"
public var thetaLength: Float
```

##### radius

```swift title="Declaration"
public var radius: Float
```

The top radius, or the base radius for a cone.

## Initializers

### init

```swift title="Declaration"
public init(
    _ radiusTop: Float = 1,
    _ radiusBottom: Float = 1,
    _ height: Float = 1,
    _ radialSegments: Float = 32,
    _ heightSegments: Float = 1,
    _ openEnded: Bool = false,
    _ thetaStart: Float = 0,
    _ thetaLength: Float = .pi * 2
)
```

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
public override func clone() -> CylinderGeometry
```

Defined in `Sources/ThreeGeometries/CylinderGeometry.swift` and module `ThreeGeometries`.

