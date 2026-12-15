---
title: "TorusGeometry"
sidebar_label: "TorusGeometry"
description: "A geometry for a torus."
---

```swift title="Declaration"
public final class TorusGeometry: BufferGeometry
```

A geometry for a torus.

```js
const geometry = new THREE.TorusGeometry( 10, 3, 16, 100 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const torus = new THREE.Mesh( geometry, material );
scene.add( torus );
```

```swift
let geometry = TorusGeometry(10, 3, 16, 100)
geometry.computeBoundingSphere()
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
    tube: Float = 0.4,
    radialSegments: Float = 12,
    tubularSegments: Float = 48,
    arc: Float = .pi * 2,
    thetaStart: Float = 0,
    thetaLength: Float = .pi * 2
)
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### tube

```swift title="Declaration"
public var tube: Float
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: Float
```

##### tubularSegments

```swift title="Declaration"
public var tubularSegments: Float
```

##### arc

```swift title="Declaration"
public var arc: Float
```

##### thetaStart

```swift title="Declaration"
public var thetaStart: Float
```

##### thetaLength

```swift title="Declaration"
public var thetaLength: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ radius: Float = 1,
    _ tube: Float = 0.4,
    _ radialSegments: Float = 12,
    _ tubularSegments: Float = 48,
    _ arc: Float = .pi * 2,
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
public override func clone() -> TorusGeometry
```

Defined in `Sources/ThreeGeometries/TorusGeometry.swift` and module `ThreeGeometries`.

