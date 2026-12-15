---
title: "SpotLight"
sidebar_label: "SpotLight"
description: "A light emitted from a single point in one direction along a cone."
---

```swift title="Declaration"
open class SpotLight: Light
```

A light emitted from a single point in one direction along a cone.

```js
const spotLight = new THREE.SpotLight( 0xffffff );
spotLight.position.set( 100, 1000, 100 );
spotLight.castShadow = true;
scene.add( spotLight );
```

```swift
let spotLight = SpotLight(0xffffff)
spotLight.position.set(100, 1000, 100)
spotLight.castShadow = true
scene.add(spotLight)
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
    _ angle: CGFloat = .pi / 3,
    _ penumbra: CGFloat = 0,
    _ decay: CGFloat = 2,
)
```

Creates a spot light with color, intensity, distance, angle, penumbra, and decay.

## Properties

### target

```swift title="Declaration"
public var target: Object3D = Object3D()
```

The target the light points toward.

### distance

```swift title="Declaration"
public var distance: CGFloat = 0
```

The maximum range of the light, where `0` means no limit.

### angle

```swift title="Declaration"
public var angle: CGFloat = .pi / 3
```

The maximum angle of light dispersion from the light direction.

### penumbra

```swift title="Declaration"
public var penumbra: CGFloat = 0
```

The percentage of the cone attenuated due to penumbra.

### decay

```swift title="Declaration"
public var decay: CGFloat = 2
```

How much the light dims along its distance.

### map

```swift title="Declaration"
public var map: Texture?
```

An optional texture modulating the light color.

### shadow

```swift title="Declaration"
public var shadow: SpotLightShadow = SpotLightShadow()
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

Defined in `Sources/ThreeObjects/Lights/SpotLight.swift` and module `ThreeObjects`.

