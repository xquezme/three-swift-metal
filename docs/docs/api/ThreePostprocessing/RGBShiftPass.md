---
title: "RGBShiftPass"
sidebar_label: "RGBShiftPass"
description: "A post-processing pass that shifts the red and blue channels."
---

```swift title="Declaration"
public final class RGBShiftPass: ShaderPass
```

A post-processing pass that shifts the red and blue channels.

```js
composer.addPass( new ShaderPass( RGBShiftShader ) );
```

```swift
composer.addPass(RGBShiftPass())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an RGB shift pass.

## Properties

### amount

```swift title="Declaration"
public var amount: CGFloat
```

The shift distance as a fraction of the texture width. Defaults to `0.005`.

### angle

```swift title="Declaration"
public var angle: CGFloat
```

The shift direction in radians. Defaults to `0`.

Defined in `Sources/ThreePostprocessing/Shaders/RGBShiftShader.swift` and module `ThreePostprocessing`.

