---
title: "GammaCorrectionPass"
sidebar_label: "GammaCorrectionPass"
description: "A post-processing pass that applies gamma correction."
---

```swift title="Declaration"
public final class GammaCorrectionPass: ShaderPass
```

A post-processing pass that applies gamma correction.

```js
composer.addPass( new ShaderPass( GammaCorrectionShader ) );
```

```swift
composer.addPass(GammaCorrectionPass())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a gamma correction pass.

Defined in `Sources/ThreePostprocessing/Shaders/GammaCorrectionShader.swift` and module `ThreePostprocessing`.

