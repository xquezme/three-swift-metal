---
title: "FXAAPass"
sidebar_label: "FXAAPass"
description: "A post-processing pass that applies FXAA antialiasing."
---

```swift title="Declaration"
public final class FXAAPass: ShaderPass
```

A post-processing pass that applies FXAA antialiasing.

```js
const fxaaPass = new FXAAPass();
composer.addPass( fxaaPass );
```

```swift
let fxaaPass = FXAAPass()
composer.addPass(fxaaPass)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an FXAA pass.

## Methods

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Sets the reciprocal resolution uniform from the buffer size.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

Defined in `Sources/ThreePostprocessing/Shaders/FXAAShader.swift` and module `ThreePostprocessing`.

