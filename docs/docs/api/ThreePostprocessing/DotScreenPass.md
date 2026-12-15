---
title: "DotScreenPass"
sidebar_label: "DotScreenPass"
description: "A post-processing pass that applies a dot screen effect."
---

```swift title="Declaration"
public final class DotScreenPass: ShaderPass
```

A post-processing pass that applies a dot screen effect.

```js
composer.addPass( new DotScreenPass( new THREE.Vector2( 0, 0 ), 0.5, 0.8 ) );
```

```swift
composer.addPass(DotScreenPass(center: Vector2(0, 0), angle: 0.5, scale: 0.8))
```

## Initializers

### init

```swift title="Declaration"
public init(
    center: Vector2 = Vector2(0.5, 0.5),
    angle: CGFloat = 1.57,
    scale: CGFloat = 1,
)
```

Creates a dot screen pass.

- Parameters:
  - center: The pattern center. Defaults to `(0.5, 0.5)`.
  - angle: The rotation in radians. Defaults to `1.57`.
  - scale: The pattern scale. Defaults to `1`.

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

Updates `tSize` from the read buffer and renders the pass.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The destination buffer when not rendering to the canvas.
  - readBuffer: The buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

Defined in `Sources/ThreePostprocessing/Shaders/DotScreenShader.swift` and module `ThreePostprocessing`.

