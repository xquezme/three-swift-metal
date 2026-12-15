---
title: "GlitchPass"
sidebar_label: "GlitchPass"
description: "Pass for creating a digital glitch effect."
---

```swift title="Declaration"
public final class GlitchPass: ShaderPass
```

Pass for creating a digital glitch effect.

```js
const glitchPass = new GlitchPass();
composer.addPass( glitchPass );
```

```swift
let glitchPass = GlitchPass()
composer.addPass(glitchPass)
```

## Initializers

### init

```swift title="Declaration"
public init(dtSize: Int = 64)
```

## Properties

### goWild

```swift title="Declaration"
public var goWild = false
```

Increases the glitch intensity when set.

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

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreePostprocessing/Passes/GlitchPass.swift` and module `ThreePostprocessing`.

