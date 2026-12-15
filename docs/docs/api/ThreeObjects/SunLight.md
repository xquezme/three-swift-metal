---
title: "SunLight"
sidebar_label: "SunLight"
description: "Sun-like parallel light with a cascaded shadow configuration."
---

```swift title="Declaration"
public final class SunLight: Light
```

Sun-like parallel light with a cascaded shadow configuration.

```js
const sun = new SunLight( 0xfff2e3, 3 );
sun.position.set( 1, 1, 1 );
```

```swift
let sun = SunLight(0xfff2e3, 3)
sun.position.set(1, 1, 1)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ color: any MaterialColorConvertible, _ intensity: CGFloat = 1)
```

## Properties

### isSunLight

```swift title="Declaration"
public let isSunLight = true
```

### shadow

```swift title="Declaration"
public var shadow = SunLightShadow()
```

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

### copy

```swift title="Declaration"
public override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

Defined in `Sources/ThreeObjects/Lights/SunLight.swift` and module `ThreeObjects`.

