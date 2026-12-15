---
title: "ConvolutionShader"
sidebar_label: "ConvolutionShader"
description: "The convolution shader definition for BloomPass and ShaderPass."
---

```swift title="Declaration"
public struct ConvolutionShader: Sendable
```

The convolution shader definition for `BloomPass` and `ShaderPass`.

The kernel is baked into the fragment shader so it fits the translator subset. The
`cKernel` uniform is kept for API parity, and `KERNEL_SIZE_FLOAT` / `KERNEL_SIZE_INT`
defines describe the tap count; create a definition with `init(sigma:kernelSize:)` to
bake a different Gaussian kernel. The default definition bakes a 25-tap kernel with
`sigma = 4`.

```js
const bloomPass = new BloomPass( 0.75 );
composer.addPass( bloomPass );
```

```swift
let bloomPass = BloomPass(strength: 0.75)
composer.addPass(bloomPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "ConvolutionShader",
    sigma: CGFloat = 4,
    kernelSize: Int = 25,
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = CopyShader.defaultVertexShader,
)
```

Creates a convolution shader definition with a baked Gaussian kernel.

- Parameters:
  - name: The shader name. Defaults to `"ConvolutionShader"`.
  - sigma: The Gaussian sigma. Defaults to `4`.
  - kernelSize: The number of taps. Defaults to `25`.
  - uniforms: Uniform values for the shader.
  - vertexShader: The vertex shader source.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The shader name.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The shader uniforms: `tDiffuse`, `uImageIncrement`, and `cKernel`.

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertex shader source.

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragment shader source.

### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions describing the kernel size.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/ConvolutionShader.swift` and module `ThreePostprocessing`.

