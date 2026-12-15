---
title: "SavePass"
sidebar_label: "SavePass"
description: "A pass that saves the contents of the read buffer into a render target."
---

```swift title="Declaration"
public final class SavePass: Pass
```

A pass that saves the contents of the read buffer into a render target.

```js
const savePass = new SavePass( customRenderTarget );
composer.addPass( savePass );
```

```swift
let savePass = SavePass(renderTarget: customRenderTarget)
composer.addPass(savePass)
```

## Initializers

### init

```swift title="Declaration"
public init(renderTarget: MetalRenderTarget? = nil)
```

Creates a save pass with an optional render target.

## Properties

### material

```swift title="Declaration"
public let material: MeshBasicMaterial
```

The material used to copy the read buffer.

### fsQuad

```swift title="Declaration"
public let fsQuad: FullScreenQuad
```

The full-screen quad used to copy the read buffer.

### renderTarget

```swift title="Declaration"
public var renderTarget: MetalRenderTarget?
```

The render target that receives the saved image.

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

Copies the read buffer into the save target.

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Resizes the save target.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the save target, material, and quad.

Defined in `Sources/ThreePostprocessing/Core/SavePass.swift` and module `ThreePostprocessing`.

