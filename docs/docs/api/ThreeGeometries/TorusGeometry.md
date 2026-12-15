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

#### Properties

##### radius

```swift title="Declaration"
public var radius: CGFloat
```

##### tube

```swift title="Declaration"
public var tube: CGFloat
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: CGFloat
```

##### tubularSegments

```swift title="Declaration"
public var tubularSegments: CGFloat
```

##### arc

```swift title="Declaration"
public var arc: CGFloat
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
    _ tube: CGFloat = 0.4,
    _ radialSegments: CGFloat = 12,
    _ tubularSegments: CGFloat = 48,
    _ arc: CGFloat = .pi * 2,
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
public override func clone() -> TorusGeometry
```

Defined in `Sources/ThreeGeometries/Primitives/TorusGeometry.swift` and module `ThreeGeometries`.

