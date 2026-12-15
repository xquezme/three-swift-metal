---
title: "BoxGeometry"
sidebar_label: "BoxGeometry"
description: "A geometry for a rectangular cuboid with a given width, height, and depth."
---

```swift title="Declaration"
public final class BoxGeometry: BufferGeometry
```

A geometry for a rectangular cuboid with a given width, height, and depth.

On creation, the cuboid is centred on the origin, with each edge parallel to one
of the axes.

```js
const geometry = new THREE.BoxGeometry( 1, 1, 1 );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
const cube = new THREE.Mesh( geometry, material );
scene.add( cube );
```

```swift
let geometry = BoxGeometry(1, 1, 1)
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
    width: Float = 1,
    height: Float = 1,
    depth: Float = 1,
    widthSegments: Float = 1,
    heightSegments: Float = 1,
    depthSegments: Float = 1
)
```

#### Properties

##### width

```swift title="Declaration"
public var width: Float
```

##### height

```swift title="Declaration"
public var height: Float
```

##### depth

```swift title="Declaration"
public var depth: Float
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: Float
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: Float
```

##### depthSegments

```swift title="Declaration"
public var depthSegments: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Float = 1,
    _ height: Float = 1,
    _ depth: Float = 1,
    _ widthSegments: Float = 1,
    _ heightSegments: Float = 1,
    _ depthSegments: Float = 1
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
public override func clone() -> BoxGeometry
```

Defined in `Sources/ThreeGeometries/BoxGeometry.swift` and module `ThreeGeometries`.

