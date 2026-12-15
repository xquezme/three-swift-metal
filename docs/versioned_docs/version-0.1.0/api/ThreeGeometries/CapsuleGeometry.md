---
title: "CapsuleGeometry"
sidebar_label: "CapsuleGeometry"
description: "A geometry for a capsule."
---

```swift title="Declaration"
public final class CapsuleGeometry: BufferGeometry
```

A geometry for a capsule.

```js
const geometry = new THREE.CapsuleGeometry( 1, 1, 4, 8, 1 );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
const capsule = new THREE.Mesh( geometry, material );
scene.add( capsule );
```

```swift
let geometry = CapsuleGeometry(1, 1, 4, 8, 1)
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
    radius: Float = 1,
    height: Float = 1,
    capSegments: Float = 4,
    radialSegments: Float = 8,
    heightSegments: Float = 1
)
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### height

```swift title="Declaration"
public var height: Float
```

##### capSegments

```swift title="Declaration"
public var capSegments: Float
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Float
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ radius: Float = 1,
    _ height: Float = 1,
    _ capSegments: Float = 4,
    _ radialSegments: Float = 8,
    _ heightSegments: Float = 1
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
public override func clone() -> CapsuleGeometry
```

Defined in `Sources/ThreeGeometries/CapsuleGeometry.swift` and module `ThreeGeometries`.

