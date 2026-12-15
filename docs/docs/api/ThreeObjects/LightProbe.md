---
title: "LightProbe"
sidebar_label: "LightProbe"
description: "A light probe that stores lighting information using spherical harmonics."
---

```swift title="Declaration"
open class LightProbe: Light
```

A light probe that stores lighting information using spherical harmonics.

```js
const lightProbe = new THREE.LightProbe();
scene.add( lightProbe );
```

```swift
let lightProbe = LightProbe()
scene.add(lightProbe)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ sh: SphericalHarmonics3,
    _ intensity: CGFloat = 1,
)
```

Creates a light probe with the given spherical harmonics and intensity.

## Properties

### sh

```swift title="Declaration"
public var sh: SphericalHarmonics3 = SphericalHarmonics3()
```

The spherical harmonics encoding the lighting information.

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

Defined in `Sources/ThreeObjects/Lights/LightProbe.swift` and module `ThreeObjects`.

