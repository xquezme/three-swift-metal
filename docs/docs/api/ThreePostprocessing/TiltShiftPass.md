---
title: "TiltShiftPass"
sidebar_label: "TiltShiftPass"
description: "A post-processing pass that fakes a tilt-shift depth of field with horizontal and vertical"
---

```swift title="Declaration"
public final class TiltShiftPass: Pass
```

A post-processing pass that fakes a tilt-shift depth of field with horizontal and vertical
blur passes.

```js
composer.addPass( new ShaderPass( HorizontalTiltShiftShader ) );
composer.addPass( new ShaderPass( VerticalTiltShiftShader ) );
```

```swift
composer.addPass(TiltShiftPass(focus: 0.35))
```

## Initializers

### init

```swift title="Declaration"
public init(focus: CGFloat = 0.35)
```

Creates a tilt-shift pass.

- Parameter focus: The focused horizontal line position in `[0, 1]`. Defaults to `0.35`.

## Properties

### horizontalUniforms

```swift title="Declaration"
public let horizontalUniforms: [String: Uniform]
```

The horizontal pass uniforms: `tDiffuse`, `h`, and `r`.

### verticalUniforms

```swift title="Declaration"
public let verticalUniforms: [String: Uniform]
```

The vertical pass uniforms: `tDiffuse`, `v`, and `r`.

### horizontalMaterial

```swift title="Declaration"
public let horizontalMaterial: ShaderMaterial
```

The horizontal blur material.

### verticalMaterial

```swift title="Declaration"
public let verticalMaterial: ShaderMaterial
```

The vertical blur material.

### focus

```swift title="Declaration"
public var focus: CGFloat
```

The vertical position of the focused horizontal line in `[0, 1]`. Defaults to `0.35`.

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

Runs the horizontal blur into an internal target and the vertical blur into the output.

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

Resizes the intermediate target and updates the blur step uniforms.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes the intermediate target, materials, and quad geometry.

Defined in `Sources/ThreePostprocessing/Shaders/HorizontalTiltShiftShader.swift` and module `ThreePostprocessing`.

