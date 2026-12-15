---
title: "SobelPass"
sidebar_label: "SobelPass"
description: "A post-processing pass that applies Sobel edge detection."
---

```swift title="Declaration"
public final class SobelPass: ShaderPass
```

A post-processing pass that applies Sobel edge detection.

```js
composer.addPass( new ShaderPass( SobelOperatorShader ) );
```

```swift
composer.addPass(SobelPass())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a Sobel edge detection pass.

Defined in `Sources/ThreePostprocessing/Shaders/SobelOperatorShader.swift` and module `ThreePostprocessing`.

