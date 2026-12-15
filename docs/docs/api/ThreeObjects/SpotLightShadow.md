---
title: "SpotLightShadow"
sidebar_label: "SpotLightShadow"
description: "The shadow configuration of spot lights."
---

```swift title="Declaration"
open class SpotLightShadow: LightShadow
```

The shadow configuration of spot lights.

```js
const shadow = new THREE.SpotLightShadow();
shadow.focus = 0.5;
```

```swift
let shadow = SpotLightShadow()
shadow.focus = 0.5
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### focus

```swift title="Declaration"
public var focus: CGFloat = 1
```

The focus of the shadow camera as a fraction of the spotlight cone.

### aspect

```swift title="Declaration"
public var aspect: CGFloat = 1
```

The texture aspect ratio of the shadow map.

## Methods

### updateMatrices

```swift title="Declaration"
open override func updateMatrices(_ light: Light)
```

### copy

```swift title="Declaration"
open override func copy(_ source: LightShadow) -> Self
```

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

Defined in `Sources/ThreeObjects/Lights/SpotLightShadow.swift` and module `ThreeObjects`.

