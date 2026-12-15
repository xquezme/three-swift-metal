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

#### Properties

##### radius

```swift title="Declaration"
public var radius: CGFloat
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: CGFloat
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: CGFloat
```

##### phiStart

```swift title="Declaration"
public var phiStart: CGFloat
```

##### phiLength

```swift title="Declaration"
public var phiLength: CGFloat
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
    _ radius: CGFloat = 1,
    _ widthSegments: CGFloat = 32,
    _ heightSegments: CGFloat = 16,
    _ phiStart: CGFloat = 0,
    _ phiLength: CGFloat = .pi * 2,
    _ thetaStart: CGFloat = 0,
    _ thetaLength: CGFloat = .pi,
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

Defined in `Sources/ThreeGeometries/Primitives/SphereGeometry.swift` and module `ThreeGeometries`.

