---
title: "RectAreaLightUniformsLib"
sidebar_label: "RectAreaLightUniformsLib"
description: "Initializes shared LTC textures for rect area light materials."
---

```swift title="Declaration"
public enum RectAreaLightUniformsLib
```

Initializes shared LTC textures for rect area light materials.

```js
RectAreaLightUniformsLib.init();
```

```swift
RectAreaLightUniformsLib.initialize()
```

## Properties

### LTC_FLOAT_1

```swift title="Declaration"
public static var LTC_FLOAT_1: DataTexture?
```

### LTC_FLOAT_2

```swift title="Declaration"
public static var LTC_FLOAT_2: DataTexture?
```

### LTC_HALF_1

```swift title="Declaration"
public static var LTC_HALF_1: DataTexture?
```

### LTC_HALF_2

```swift title="Declaration"
public static var LTC_HALF_2: DataTexture?
```

## Methods

### initialize

```swift title="Declaration"
public static func initialize()
```

Creates and caches the LTC texture set.

Defined in `Sources/ThreeHelpers/Lights/RectAreaLightUniformsLib.swift` and module `ThreeHelpers`.

