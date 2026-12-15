---
title: "OutputPass"
sidebar_label: "OutputPass"
description: "A post-processing pass that applies tone mapping and output color space transfer."
---

```swift title="Declaration"
public final class OutputPass: ShaderPass
```

A post-processing pass that applies tone mapping and output color space transfer.

The renderer writes linear values into sRGB attachments and applies `SRGB_TRANSFER` for
non-sRGB destinations. `OutputPass` follows that rule: it enables the shader's sRGB transfer
only when the destination is not an sRGB attachment, avoiding a double transfer when writing
to sRGB composer buffers or the canvas. Tone mapping operators are available through the
material's defines or the renderer's `toneMapping` setting.

```js
const outputPass = new OutputPass();
composer.addPass( outputPass );
```

```swift
let outputPass = OutputPass()
composer.addPass(outputPass)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an output pass.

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

Renders the output shader with transfer defines matching the destination format.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The destination buffer when not rendering to the canvas.
  - readBuffer: The buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

Defined in `Sources/ThreePostprocessing/Shaders/OutputShader.swift` and module `ThreePostprocessing`.

