---
title: "HemisphereLight"
sidebar_label: "HemisphereLight"
description: "A light positioned above the scene with color fading from sky to ground."
---

```swift title="Declaration"
open class HemisphereLight: Light
```

A light positioned above the scene with color fading from sky to ground.

```js
const light = new THREE.HemisphereLight( 0xffffbb, 0x080820, 1 );
scene.add( light );
```

```swift
let light = HemisphereLight(0xffffbb, 0x080820, 1)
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
    _ skyColor: any MaterialColorConvertible,
    _ groundColor: any MaterialColorConvertible = Color(0xffffff),
    _ intensity: CGFloat = 1,
)
```

Creates a hemisphere light with sky, ground, and intensity values.

## Properties

### groundColor

```swift title="Declaration"
public var groundColor: Color = Color(0xffffff)
```

The light's ground color.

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

Defined in `Sources/ThreeObjects/Lights/HemisphereLight.swift` and module `ThreeObjects`.

