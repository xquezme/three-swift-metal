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

#### Properties

##### innerRadius

```swift title="Declaration"
public var innerRadius: CGFloat
```

##### outerRadius

```swift title="Declaration"
public var outerRadius: CGFloat
```

##### thetaSegments

```swift title="Declaration"
public var thetaSegments: CGFloat
```

##### phiSegments

```swift title="Declaration"
public var phiSegments: CGFloat
```

##### thetaStart

```swift title="Declaration"
public var thetaStart: CGFloat
```

##### thetaLength

```swift title="Declaration"
public var thetaLength: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ innerRadius: CGFloat = 0.5,
    _ outerRadius: CGFloat = 1,
    _ thetaSegments: CGFloat = 32,
    _ phiSegments: CGFloat = 1,
    _ thetaStart: CGFloat = 0,
    _ thetaLength: CGFloat = .pi * 2,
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

Defined in `Sources/ThreeGeometries/Primitives/RingGeometry.swift` and module `ThreeGeometries`.

