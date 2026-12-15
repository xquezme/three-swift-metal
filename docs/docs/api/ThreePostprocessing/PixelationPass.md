---
title: "PixelationPass"
sidebar_label: "PixelationPass"
description: "A post-processing pass that quantizes the image into uniform pixel blocks."
---

```swift title="Declaration"
public final class PixelationPass: ShaderPass
```

A post-processing pass that quantizes the image into uniform pixel blocks.

```js
const pixelationPass = new ShaderPass( pixelationShader );
composer.addPass( pixelationPass );
```

```swift
composer.addPass(PixelationPass(pixelSize: 4))
```

## Initializers

### init

```swift title="Declaration"
public init(pixelSize: CGFloat = 4)
```

Creates a pixelation pass.

- Parameter pixelSize: The size of a pixel block in pixels. Defaults to `4`.

## Properties

### pixelSize

```swift title="Declaration"
public var pixelSize: CGFloat
```

The size of a pixel block in pixels. Defaults to `4`.

Defined in `Sources/ThreePostprocessing/Passes/PixelationPass.swift` and module `ThreePostprocessing`.

