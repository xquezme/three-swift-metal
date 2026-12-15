---
title: "PlaneGeometry"
sidebar_label: "PlaneGeometry"
description: "A geometry for a plane."
---

```swift title="Declaration"
public final class PlaneGeometry: BufferGeometry
```

A geometry for a plane.

```js
const geometry = new THREE.PlaneGeometry( 1, 1 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00, side: THREE.DoubleSide } );
const plane = new THREE.Mesh( geometry, material );
scene.add( plane );
```

```swift
let geometry = PlaneGeometry(1, 1)
geometry.computeBoundingBox()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Properties

##### width

```swift title="Declaration"
public var width: CGFloat
```

##### height

```swift title="Declaration"
public var height: CGFloat
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: CGFloat
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: CGFloat = 1,
    _ height: CGFloat = 1,
    _ widthSegments: CGFloat = 1,
    _ heightSegments: CGFloat = 1,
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
public override func clone() -> PlaneGeometry
```

Defined in `Sources/ThreeGeometries/Primitives/PlaneGeometry.swift` and module `ThreeGeometries`.

