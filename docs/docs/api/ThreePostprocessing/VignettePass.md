---
title: "VignettePass"
sidebar_label: "VignettePass"
description: "A post-processing pass that applies the vignette shader."
---

```swift title="Declaration"
public final class VignettePass: ShaderPass
```

A post-processing pass that applies the vignette shader.

```js
composer.addPass( new ShaderPass( VignetteShader ) );
```

```swift
composer.addPass(ShaderPass(shader: .vignette))
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a vignette pass.

## Properties

### offset

```swift title="Declaration"
public var offset: CGFloat
```

The vignette offset. Defaults to `1`.

### darkness

```swift title="Declaration"
public var darkness: CGFloat
```

The vignette darkness. Defaults to `1`.

Defined in `Sources/ThreePostprocessing/Shaders/VignetteShader.swift` and module `ThreePostprocessing`.

