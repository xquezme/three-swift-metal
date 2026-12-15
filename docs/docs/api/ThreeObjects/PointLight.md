---
title: "PointLight"
sidebar_label: "PointLight"
description: "A light emitted from a single point in all directions."
---

```swift title="Declaration"
open class PointLight: Light
```

A light emitted from a single point in all directions.

```js
const light = new THREE.PointLight( 0xff0000, 1, 100 );
light.position.set( 50, 50, 50 );
scene.add( light );
```

```swift
let light = PointLight(0xff0000, 1, 100)
light.position.set(50, 50, 50)
scene.add(light)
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
    _ intensity: CGFloat = 1,
    _ distance: CGFloat = 0,
    _ decay: CGFloat = 2,
)
```

Creates a point light with color, intensity, distance, and decay.

## Properties

### distance

```swift title="Declaration"
public var distance: CGFloat = 0
```

The maximum range of the light, where `0` means no limit.

### decay

```swift title="Declaration"
public var decay: CGFloat = 2
```

How much the light dims along its distance.

### shadow

```swift title="Declaration"
public var shadow: PointLightShadow = PointLightShadow()
```

The light's shadow configuration.

### power

```swift title="Declaration"
public var power: CGFloat
```

The light's luminous power in lumens.

## Methods

### dispose

```swift title="Declaration"
open override func dispose()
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

Defined in `Sources/ThreeObjects/Lights/PointLight.swift` and module `ThreeObjects`.

