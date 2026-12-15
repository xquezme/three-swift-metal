---
title: "WebGLTextureUtils"
sidebar_label: "WebGLTextureUtils"
description: "Native texture blitting utilities corresponding to the WebGL texture helper."
---

```swift title="Declaration"
public enum WebGLTextureUtils
```

Native texture blitting utilities corresponding to the WebGL texture helper.

Renders a texture into an offscreen Metal target and returns a readable texture.

```js
const readable = WebGLTextureUtils.decompress( compressedTexture );
```

```swift
let readable = try WebGLTextureUtils.decompress(compressedTexture)
```

## Methods

### decompress

```swift title="Declaration"
public static func decompress(
    _ texture: Texture,
    maxTextureSize: Int = Int.max,
    renderer: MetalRenderer? = nil,
) throws -> Texture
```

Returns an uncompressed readable texture by rendering the source texture.

Defined in `Sources/ThreeRenderMetal/Resources/TextureUtilsBlit.swift` and module `ThreeRenderMetal`.

