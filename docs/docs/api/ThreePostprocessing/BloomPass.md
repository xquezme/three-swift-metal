---
title: "BloomPass"
sidebar_label: "BloomPass"
description: "A post-processing pass that adds a Gaussian blur of the scene to itself."
---

```swift title="Declaration"
public final class BloomPass: Pass
```

A post-processing pass that adds a Gaussian blur of the scene to itself.

The pass filters the read buffer with a separable convolution kernel in two internal render
targets, then adds the blurred result to the scene. `UnrealBloomPass` provides a higher
quality mip-based alternative.

```js
const effectBloom = new BloomPass( 0.75 );
composer.addPass( effectBloom );
```

```swift
let effectBloom = BloomPass(strength: 0.75)
composer.addPass(effectBloom)
```

## Initializers

### init

```swift title="Declaration"
public init(strength: CGFloat = 1, kernelSize: Int = 25, sigma: CGFloat = 4)
```

Creates a bloom pass.

- Parameters:
  - strength: The bloom strength. Defaults to `1`.
  - kernelSize: The number of convolution taps. Defaults to `25`.
  - sigma: The Gaussian sigma. Defaults to `4`.

## Properties

### blurX

```swift title="Declaration"
public static let blurX = Vector2(0.001953125, 0)
```

The horizontal blur increment.

### blurY

```swift title="Declaration"
public static let blurY = Vector2(0, 0.001953125)
```

The vertical blur increment.

### combineUniforms

```swift title="Declaration"
public let combineUniforms: [String: Uniform]
```

The combine pass uniforms: `tDiffuse` and `strength`.

### materialCombine

```swift title="Declaration"
public let materialCombine: ShaderMaterial
```

The additive combine material.

### convolutionUniforms

```swift title="Declaration"
public let convolutionUniforms: [String: Uniform]
```

The convolution pass uniforms: `tDiffuse`, `uImageIncrement`, and `cKernel`.

### materialConvolution

```swift title="Declaration"
public let materialConvolution: ShaderMaterial
```

The convolution material.

## Methods

### render

```swift title="Declaration"
public override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

Runs the horizontal and vertical convolution and composites the blur over the scene.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The destination buffer when not rendering to the canvas.
  - readBuffer: The buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Resizes the internal convolution buffers.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes the internal buffers, materials, and quad geometry.

Defined in `Sources/ThreePostprocessing/Passes/BloomPass.swift` and module `ThreePostprocessing`.

