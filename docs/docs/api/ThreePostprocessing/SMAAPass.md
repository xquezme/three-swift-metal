---
title: "SMAAPass"
sidebar_label: "SMAAPass"
description: "Applies Subpixel Morphological Antialiasing using three full-screen passes."
---

```swift title="Declaration"
public final class SMAAPass: Pass
```

Applies Subpixel Morphological Antialiasing using three full-screen passes.

```js
const smaaPass = new SMAAPass();
composer.addPass( smaaPass );
```

```swift
let smaaPass = SMAAPass()
composer.addPass(smaaPass)
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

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

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreePostprocessing/Passes/SMAAPass.swift` and module `ThreePostprocessing`.

