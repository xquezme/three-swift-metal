---
title: "AfterimagePass"
sidebar_label: "AfterimagePass"
description: "A post-processing pass that blends the previous frame into the current frame."
---

```swift title="Declaration"
public final class AfterimagePass: Pass
```

A post-processing pass that blends the previous frame into the current frame.

```js
const afterimagePass = new AfterimagePass( 0.9 );
composer.addPass( afterimagePass );
```

```swift
let afterimagePass = AfterimagePass(damp: 0.9)
composer.addPass(afterimagePass)
```

## Initializers

### init

```swift title="Declaration"
public init(damp: CGFloat = 0.96)
```

Creates an afterimage pass.

- Parameter damp: The damping intensity. Defaults to `0.96`.

## Properties

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The pass uniforms: `damp`, `tOld`, and `tNew`.

### damp

```swift title="Declaration"
public var damp: CGFloat
```

The damping intensity in `[0, 1]`. A higher value means a stronger afterimage.

### compFsMaterial

```swift title="Declaration"
public let compFsMaterial: ShaderMaterial
```

The composition material.

### copyFsMaterial

```swift title="Declaration"
public let copyFsMaterial: ShaderMaterial
```

The copy material.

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

Renders the composition into an internal buffer and copies it to the destination.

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

Resizes the internal history buffers.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes the internal buffers, materials, and quad geometry.

Defined in `Sources/ThreePostprocessing/Shaders/AfterimageShader.swift` and module `ThreePostprocessing`.

