---
title: "RectAreaLightTexturesLib"
sidebar_label: "RectAreaLightTexturesLib"
description: "Provides the linear transform cosine (LTC) lookup textures used by rect area lights."
---

```swift title="Declaration"
public final class RectAreaLightTexturesLib
```

Provides the linear transform cosine (LTC) lookup textures used by rect area lights.

```js
const textures = RectAreaLightTexturesLib.init();
```

```swift
let textures = RectAreaLightTexturesLib.initialize()
```

## Properties

### LTC_HALF_1

```swift title="Declaration"
public var LTC_HALF_1: DataTexture = DataTexture()
```

### LTC_HALF_2

```swift title="Declaration"
public var LTC_HALF_2: DataTexture = DataTexture()
```

### LTC_FLOAT_1

```swift title="Declaration"
public var LTC_FLOAT_1: DataTexture = DataTexture()
```

### LTC_FLOAT_2

```swift title="Declaration"
public var LTC_FLOAT_2: DataTexture = DataTexture()
```

## Methods

### initialize

```swift title="Declaration"
public static func initialize() -> RectAreaLightTexturesLib
```

Creates and returns LTC lookup textures.

### init

```swift title="Declaration"
public static func `init`() -> RectAreaLightTexturesLib
```

Defined in `Sources/ThreeHelpers/Lights/RectAreaLightTexturesLib.swift` and module `ThreeHelpers`.

