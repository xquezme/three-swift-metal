---
title: "RingGeometry"
sidebar_label: "RingGeometry"
description: "A geometry for a two-dimensional ring."
---

```swift title="Declaration"
public final class RingGeometry: BufferGeometry
```

A geometry for a two-dimensional ring.

```js
const geometry = new THREE.RingGeometry( 1, 5, 32 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
const mesh = new THREE.Mesh( geometry, material );
scene.add( mesh );
```

```swift
let geometry = RingGeometry(1, 5, 32)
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
    innerRadius: Float = 0.5,
    outerRadius: Float = 1,
    thetaSegments: Float = 32,
    phiSegments: Float = 1,
    thetaStart: Float = 0,
    thetaLength: Float = .pi * 2
)
```

#### Properties

##### innerRadius

```swift title="Declaration"
public var innerRadius: Float
```

##### outerRadius

```swift title="Declaration"
public var outerRadius: Float
```

##### thetaSegments

```swift title="Declaration"
public var thetaSegments: Float
```

##### phiSegments

```swift title="Declaration"
public var phiSegments: Float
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
    _ innerRadius: Float = 0.5,
    _ outerRadius: Float = 1,
    _ thetaSegments: Float = 32,
    _ phiSegments: Float = 1,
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
public override func clone() -> RingGeometry
```

Defined in `Sources/ThreeGeometries/RingGeometry.swift` and module `ThreeGeometries`.

