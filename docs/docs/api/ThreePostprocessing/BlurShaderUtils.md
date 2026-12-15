---
title: "BlurShaderUtils"
sidebar_label: "BlurShaderUtils"
description: "Sampling helpers for kernel-based post-processing shaders."
---

```swift title="Declaration"
public enum BlurShaderUtils
```

Sampling helpers for kernel-based post-processing shaders.

```js
const weights = BlurShaderUtils.createSampleWeights( 4, 1.0 );
```

```swift
let weights = BlurShaderUtils.createSampleWeights(4, 1.0)
```

## Methods

### createSampleWeights

```swift title="Declaration"
public static func createSampleWeights(_ kernelRadius: Int, _ stdDev: CGFloat) -> [CGFloat]
```

Creates normalized Gaussian sample weights for a kernel radius.

### createSampleOffsets

```swift title="Declaration"
public static func createSampleOffsets(_ kernelRadius: Int, _ uvIncrement: Vector2) -> [Vector2]
```

Creates sample offsets along a UV increment.

### configure

```swift title="Declaration"
public static func configure(
    _ shader: inout ShaderPass.Shader,
    _ kernelRadius: Int,
    _ stdDev: CGFloat,
    _ uvIncrement: Vector2,
)
```

Updates a shader definition's kernel radius, offsets, and weights.

Defined in `Sources/ThreePostprocessing/Shaders/DepthLimitedBlurShader.swift` and module `ThreePostprocessing`.

