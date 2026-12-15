---
title: "ClearMaskPass"
sidebar_label: "ClearMaskPass"
description: "A post-processing pass that clears the stencil mask set by MaskPass."
---

```swift title="Declaration"
public final class ClearMaskPass: Pass
```

A post-processing pass that clears the stencil mask set by `MaskPass`.

```js
const clearMaskPass = new ClearMaskPass();
composer.addPass( clearMaskPass );
```

```swift
let clearMaskPass = ClearMaskPass()
composer.addPass(clearMaskPass)
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

Creates a mask-clearing pass.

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

Defined in `Sources/ThreePostprocessing/Core/MaskPass.swift` and module `ThreePostprocessing`.

