---
title: "HTMLTexture"
sidebar_label: "HTMLTexture"
description: "Creates a texture from a two-dimensional canvas element."
---

```swift title="Declaration"
open class HTMLTexture: Texture
```

Creates a texture from a two-dimensional canvas element.

This mirrors Three.js `HTMLTexture`: the texture disables mipmap generation and marks
itself for upload immediately because canvas-backed images change outside the renderer.

```js
const canvas = document.createElement( 'canvas' );
const texture = new THREE.HTMLTexture( canvas );
```

```swift
let canvas = createCanvasElement(width: 128, height: 128)
let texture = HTMLTexture(canvas)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ element: (any Canvas2D)? = nil,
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

Defined in `Sources/ThreeTextures/Sources/HTMLTexture.swift` and module `ThreeTextures`.

