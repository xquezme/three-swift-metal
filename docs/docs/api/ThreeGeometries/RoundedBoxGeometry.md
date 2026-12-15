---
title: "RoundedBoxGeometry"
sidebar_label: "RoundedBoxGeometry"
description: "A box geometry with rounded corners and edges."
---

```swift title="Declaration"
public final class RoundedBoxGeometry: BufferGeometry
```

A box geometry with rounded corners and edges.

```js
const geometry = new RoundedBoxGeometry();
const material = new THREE.MeshStandardMaterial( { color: 0x00ff00 } );
const cube = new THREE.Mesh( geometry, material );
scene.add( cube );
```

```swift
let geometry = RoundedBoxGeometry()
let material = MeshStandardMaterial(parameters: .init(color: 0x00ff00))
let cube = Mesh(geometry, material)
scene.add(cube)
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

##### segments

```swift title="Declaration"
public var segments: Int
```

##### radius

```swift title="Declaration"
public var radius: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: CGFloat = 1,
    _ height: CGFloat = 1,
    _ depth: CGFloat = 1,
    segments: Int = 2,
    radius: CGFloat = 0.1,
)
```

Creates a rounded box geometry.

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### fromJSON

```swift title="Declaration"
public static func fromJSON(_ data: [String: Any]) -> RoundedBoxGeometry
```

Creates a rounded box geometry from a JSON object.

Defined in `Sources/ThreeGeometries/Primitives/RoundedBoxGeometry.swift` and module `ThreeGeometries`.

