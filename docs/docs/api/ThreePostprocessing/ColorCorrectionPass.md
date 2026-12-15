---
title: "ColorCorrectionPass"
sidebar_label: "ColorCorrectionPass"
description: "A post-processing pass that applies color correction."
---

```swift title="Declaration"
public final class ColorCorrectionPass: ShaderPass
```

A post-processing pass that applies color correction.

```js
composer.addPass( new ShaderPass( ColorCorrectionShader ) );
```

```swift
composer.addPass(ColorCorrectionPass())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a color correction pass.

## Properties

### powRGB

```swift title="Declaration"
public var powRGB: Vector3
```

The per-channel exponent applied after adding the offset. Defaults to `(2, 2, 2)`.

### mulRGB

```swift title="Declaration"
public var mulRGB: Vector3
```

The per-channel multiplier. Defaults to `(1, 1, 1)`.

### addRGB

```swift title="Declaration"
public var addRGB: Vector3
```

The per-channel offset added before exponentiation. Defaults to `(0, 0, 0)`.

Defined in `Sources/ThreePostprocessing/Shaders/ColorCorrectionShader.swift` and module `ThreePostprocessing`.

