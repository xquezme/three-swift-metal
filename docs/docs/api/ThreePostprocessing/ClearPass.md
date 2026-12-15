---
title: "ClearPass"
sidebar_label: "ClearPass"
description: "A post-processing pass that clears the current read buffer or the canvas."
---

```swift title="Declaration"
public final class ClearPass: Pass
```

A post-processing pass that clears the current read buffer or the canvas.

The pass clears into the read buffer when `renderToScreen` is `false` and into the canvas
when it is `true`, without swapping buffers (`needsSwap` is `false`). The renderer's clear
color and alpha are restored after the clear.

```js
const clearPass = new ClearPass( 0x000000, 0 );
composer.addPass( clearPass );
```

```swift
let clearPass = ClearPass(color: Color(0x000000), alpha: 0)
composer.addPass(clearPass)
```

## Initializers

### init

```swift title="Declaration"
public init(color: Color? = nil, alpha: CGFloat = 0, clearDepth: Bool = true)
```

Creates a clear pass.

- Parameters:
  - color: The clear color. `nil` resolves to black (`0x000000`), matching Three.js.
  - alpha: The clear alpha. Defaults to `0`.
  - clearDepth: Whether to clear depth as well as color. Defaults to `true`.

## Properties

### clearColor

```swift title="Declaration"
public var clearColor: Color
```

The clear color. Defaults to black.

### clearAlpha

```swift title="Declaration"
public var clearAlpha: CGFloat
```

The clear alpha. Defaults to `0`.

### clearDepth

```swift title="Declaration"
public var clearDepth: Bool
```

Whether depth is cleared together with color. Defaults to `true`.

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

Clears the read buffer or the canvas.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The write buffer; a clear pass does not write into it.
  - readBuffer: The buffer cleared when not rendering to the canvas.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

Defined in `Sources/ThreePostprocessing/Core/ClearPass.swift` and module `ThreePostprocessing`.

