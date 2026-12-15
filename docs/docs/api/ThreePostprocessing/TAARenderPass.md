---
title: "TAARenderPass"
sidebar_label: "TAARenderPass"
description: "Accumulates jittered camera samples across frames for temporal anti-aliasing."
---

```swift title="Declaration"
public final class TAARenderPass: SSAARenderPass
```

Accumulates jittered camera samples across frames for temporal anti-aliasing.

```js
const taaRenderPass = new TAARenderPass( scene, camera );
taaRenderPass.unbiased = false;
composer.addPass( taaRenderPass );
```

```swift
let taaRenderPass = TAARenderPass(scene: scene, camera: camera)
taaRenderPass.unbiased = false
composer.addPass(taaRenderPass)
```

## Initializers

### init

```swift title="Declaration"
public override init(
    scene: Scene,
    camera: Camera,
    clearColor: Color = Color(0, 0, 0),
    clearAlpha: CGFloat = 0,
)
```

Creates a TAA render pass.

## Properties

### accumulate

```swift title="Declaration"
public var accumulate: Bool = false
```

Whether render results accumulate across frames.

### accumulateIndex

```swift title="Declaration"
public var accumulateIndex: Int = -1
```

The accumulation index in the jitter sequence.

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

Defined in `Sources/ThreePostprocessing/Passes/TAARenderPass.swift` and module `ThreePostprocessing`.

