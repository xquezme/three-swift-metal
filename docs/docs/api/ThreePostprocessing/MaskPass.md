---
title: "MaskPass"
sidebar_label: "MaskPass"
description: "A post-processing pass that writes a stencil mask from a scene."
---

```swift title="Declaration"
public final class MaskPass: Pass
```

A post-processing pass that writes a stencil mask from a scene.

Subsequent passes draw only where the stencil buffer matches the mask. Use a render
target with a `.depth32Float_stencil8` depth attachment.

```js
const maskPass = new MaskPass( scene, camera );
composer.addPass( maskPass );
```

```swift
let maskPass = MaskPass(scene: scene, camera: camera)
composer.addPass(maskPass)
```

## Initializers

### init

```swift title="Declaration"
public init(scene: Scene, camera: Camera)
```

Creates a mask pass for the given scene and camera.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene that defines the mask.

### camera

```swift title="Declaration"
public let camera: Camera
```

The camera used to render the mask scene.

### inverse

```swift title="Declaration"
public var inverse = false
```

Whether the mask is inverted.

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

