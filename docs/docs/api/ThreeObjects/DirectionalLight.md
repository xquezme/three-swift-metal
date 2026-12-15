---
title: "DirectionalLight"
sidebar_label: "DirectionalLight"
description: "A light emitted in a specific direction, pointing from its position to its target."
---

```swift title="Declaration"
open class DirectionalLight: Light
```

A light emitted in a specific direction, pointing from its position to its target.

```js
const directionalLight = new THREE.DirectionalLight( 0xffffff, 0.5 );
scene.add( directionalLight );
```

```swift
let directionalLight = DirectionalLight(0xffffff, 0.5)
scene.add(directionalLight)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### target

```swift title="Declaration"
public var target: Object3D = Object3D()
```

The target the light points toward.

### shadow

```swift title="Declaration"
public var shadow: DirectionalLightShadow = DirectionalLightShadow()
```

The light's shadow configuration.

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

Defined in `Sources/ThreeObjects/Lights/DirectionalLight.swift` and module `ThreeObjects`.

