---
title: "RectAreaLight"
sidebar_label: "RectAreaLight"
description: "A light emitted uniformly across a rectangular plane."
---

```swift title="Declaration"
open class RectAreaLight: Light
```

A light emitted uniformly across a rectangular plane.

```js
const rectLight = new THREE.RectAreaLight( 0xffffff, 1, 10, 10 );
rectLight.position.set( 5, 5, 0 );
rectLight.lookAt( 0, 0, 0 );
scene.add( rectLight );
```

```swift
let rectLight = RectAreaLight(0xffffff, 1, 10, 10)
rectLight.position.set(5, 5, 0)
rectLight.lookAt(0, 0, 0)
scene.add(rectLight)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ color: any MaterialColorConvertible,
    _ intensity: Float = 1,
    _ width: Float = 10,
    _ height: Float = 10
)
```

Creates a rectangular area light with color, intensity, width, and height.

## Properties

### width

```swift title="Declaration"
public var width: Float = 10
```

The width of the light.

### height

```swift title="Declaration"
public var height: Float = 10
```

The height of the light.

### power

```swift title="Declaration"
public var power: Float
```

The light's luminous power in lumens.

## Methods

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

Defined in `Sources/ThreeObjects/RectAreaLight.swift` and module `ThreeObjects`.

