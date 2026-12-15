---
title: "CompressedTexture"
sidebar_label: "CompressedTexture"
description: "Creates a texture based on data in compressed form."
---

```swift title="Declaration"
open class CompressedTexture: Texture
```

Creates a texture based on data in compressed form.

Compressed textures are usually supplied by a compressed texture loader. Mipmaps must be
embedded in the compressed data.

```js
const texture = new THREE.CompressedTexture( mipmaps, width, height, format, type );
```

```swift
let texture = CompressedTexture(mipmaps, width, height, format, type)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ mipmaps: [TextureMipmap] = [],
    _ width: Int = 0,
    _ height: Int = 0,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ mapping: TextureMapping = UVMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = LinearFilter,
    _ minFilter: TextureFilter = LinearMipmapLinearFilter,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ colorSpace: ColorSpace = NoColorSpace,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

Defined in `Sources/ThreeTextures/Data/CompressedTexture.swift` and module `ThreeTextures`.

