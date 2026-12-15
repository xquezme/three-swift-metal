---
title: "SphereGeometry"
sidebar_label: "SphereGeometry"
description: "A geometry for a sphere."
---

```swift title="Declaration"
public final class SphereGeometry: BufferGeometry
```

A geometry for a sphere.

```js
const geometry = new THREE.SphereGeometry( 15, 32, 16 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const sphere = new THREE.Mesh( geometry, material );
scene.add( sphere );
```

```swift
let geometry = SphereGeometry(15, 32, 16)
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
    widthSegments: Float = 32,
    heightSegments: Float = 16,
    phiStart: Float = 0,
    phiLength: Float = .pi * 2,
    thetaStart: Float = 0,
    thetaLength: Float = .pi
)
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: Float
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: Float
```

##### phiStart

```swift title="Declaration"
public var phiStart: Float
```

##### phiLength

```swift title="Declaration"
public var phiLength: Float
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
    _ widthSegments: Float = 32,
    _ heightSegments: Float = 16,
    _ phiStart: Float = 0,
    _ phiLength: Float = .pi * 2,
    _ thetaStart: Float = 0,
    _ thetaLength: Float = .pi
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
public override func clone() -> SphereGeometry
```

Defined in `Sources/ThreeGeometries/SphereGeometry.swift` and module `ThreeGeometries`.

