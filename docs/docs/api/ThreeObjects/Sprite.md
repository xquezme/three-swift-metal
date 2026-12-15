---
title: "Sprite"
sidebar_label: "Sprite"
description: "A plane that always faces the camera, usually with a partially transparent texture."
---

```swift title="Declaration"
open class Sprite: Object3D
```

A plane that always faces the camera, usually with a partially transparent texture.

```js
const material = new THREE.SpriteMaterial( { map: texture } );
const sprite = new THREE.Sprite( material );
scene.add( sprite );
```

```swift
let material = SpriteMaterial(parameters: .init(map: texture))
let sprite = Sprite(material)
scene.add(sprite)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ material: SpriteMaterial)
```

Creates a sprite with the given material.

## Properties

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry
```

The sprite geometry.

### material

```swift title="Declaration"
public var material: SpriteMaterial = SpriteMaterial()
```

The sprite material.

### center

```swift title="Declaration"
public var center: Vector2 = Vector2(0.5, 0.5)
```

The anchor point of the sprite, and the point around which it rotates.

### count

```swift title="Declaration"
public var count: Int = 1
```

The number of instances of this sprite.

## Methods

### intersectsFrustum

```swift title="Declaration"
open override func intersectsFrustum(_ frustum: Any) -> Bool
```

### raycast

```swift title="Declaration"
open override func raycast(
    _ raycaster: Raycaster,
    _ intersects: inout [Raycaster.Intersection],
) -> Bool
```

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Defined in `Sources/ThreeObjects/Lines/Sprite.swift` and module `ThreeObjects`.

