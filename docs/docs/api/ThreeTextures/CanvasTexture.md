---
title: "CanvasTexture"
sidebar_label: "CanvasTexture"
description: "Creates a texture from a two-dimensional canvas."
---

```swift title="Declaration"
open class CanvasTexture: Texture
```

Creates a texture from a two-dimensional canvas.

The texture marks itself for upload immediately because the canvas can be used for rendering
directly.

```js
const canvas = document.createElement( 'canvas' );
const texture = new THREE.CanvasTexture( canvas );
```

```swift
let canvas = CGContextCanvas(width: 128, height: 128)
let texture = CanvasTexture(canvas)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ canvas: (any Canvas2D)? = nil,
    _ mapping: TextureMapping = UVMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = LinearFilter,
    _ minFilter: TextureFilter = LinearMipmapLinearFilter,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

Defined in `Sources/ThreeTextures/Canvas/CanvasTexture.swift` and module `ThreeTextures`.

