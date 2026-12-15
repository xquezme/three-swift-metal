---
title: "TexturePass"
sidebar_label: "TexturePass"
description: "A post-processing pass that renders a texture over the full screen."
---

```swift title="Declaration"
public final class TexturePass: Pass
```

A post-processing pass that renders a texture over the full screen.

The pass draws a `MeshBasicMaterial` quad with `map`, `opacity`, and the `premultiplyAlpha`
blend mode, without swapping buffers (`needsSwap` is `false`). Image textures and render
target textures both sample upright. When the opacity is below `1`, the material uses
transparent normal blending over the destination contents.

```js
const texturePass = new TexturePass( texture );
composer.addPass( texturePass );
```

```swift
let texturePass = TexturePass(map: texture)
composer.addPass(texturePass)
```

## Initializers

### init

```swift title="Declaration"
public init(map: Texture? = nil, opacity: CGFloat = 1, premultiplyAlpha: Bool = false)
```

Creates a texture pass.

- Parameters:
  - map: The texture to render.
  - opacity: The opacity applied to the texture. Defaults to `1`.
  - premultiplyAlpha: Whether the texture uses premultiplied alpha. Defaults to `false`.

## Properties

### map

```swift title="Declaration"
public var map: Texture?
```

The texture to render.

### opacity

```swift title="Declaration"
public var opacity: CGFloat
```

The opacity applied to the texture. Defaults to `1`.

### premultiplyAlpha

```swift title="Declaration"
public var premultiplyAlpha: Bool
```

Whether the source texture contains premultiplied alpha and uses premultiplied blending.

### material

```swift title="Declaration"
public var material: MeshBasicMaterial
```

The material used to render the full-screen quad.

### fsQuad

```swift title="Declaration"
public let fsQuad: FullScreenQuad
```

The full-screen quad helper used to render the pass.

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

Renders the texture quad into the read buffer or the canvas.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The write buffer; a texture pass does not write into it.
  - readBuffer: The buffer used when the pass does not render to the canvas.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes the material and the full-screen quad geometry.

Defined in `Sources/ThreePostprocessing/Core/TexturePass.swift` and module `ThreePostprocessing`.

