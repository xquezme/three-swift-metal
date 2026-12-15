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

#### Properties

##### width

```swift title="Declaration"
public var width: CGFloat
```

##### height

```swift title="Declaration"
public var height: CGFloat
```

##### depth

```swift title="Declaration"
public var depth: CGFloat
```

##### widthSegments

```swift title="Declaration"
public var widthSegments: CGFloat
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: CGFloat
```

##### depthSegments

```swift title="Declaration"
public var depthSegments: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: CGFloat = 1,
    _ height: CGFloat = 1,
    _ depth: CGFloat = 1,
    _ widthSegments: CGFloat = 1,
    _ heightSegments: CGFloat = 1,
    _ depthSegments: CGFloat = 1,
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

Defined in `Sources/ThreeGeometries/Primitives/BoxGeometry.swift` and module `ThreeGeometries`.

