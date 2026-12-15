---
title: "WebGPUTextureUtils"
sidebar_label: "WebGPUTextureUtils"
description: "Native texture blitting utilities corresponding to the WebGPU texture helper."
---

```swift title="Declaration"
public enum WebGPUTextureUtils
```

Native texture blitting utilities corresponding to the WebGPU texture helper.

```js
const readable = await WebGPUTextureUtils.decompress( compressedTexture );
```

```swift
let readable = try await WebGPUTextureUtils.decompress(compressedTexture)
```

## Methods

### decompress

```swift title="Declaration"
public static func decompress(
    _ texture: Texture,
    maxTextureSize: Int = Int.max,
    renderer: MetalRenderer? = nil,
) async throws -> Texture
```

Asynchronously returns an uncompressed readable texture.

Defined in `Sources/ThreeRenderMetal/Resources/TextureUtilsBlit.swift` and module `ThreeRenderMetal`.

