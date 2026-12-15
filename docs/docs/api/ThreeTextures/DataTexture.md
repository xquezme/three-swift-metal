---
title: "DataTexture"
sidebar_label: "DataTexture"
description: "Creates a texture directly from raw buffer data."
---

```swift title="Declaration"
open class DataTexture: Texture
```

Creates a texture directly from raw buffer data.

The interpretation of the data depends on `format` and `type`. With `RGBAFormat` and
`UnsignedByteType`, four values describe one texel: red, green, blue, and alpha.

```js
const data = new Uint8Array( 4 * 4 * 4 );
const texture = new THREE.DataTexture( data, 4, 4 );
texture.needsUpdate = true;
```

```swift
let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 4))
let texture = DataTexture(data, 4, 4)
texture.needsUpdate = true
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ data: TypedArray? = nil,
    _ width: Int = 1,
    _ height: Int = 1,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ mapping: TextureMapping = UVMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = NearestFilter,
    _ minFilter: TextureFilter = NearestFilter,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ colorSpace: ColorSpace = NoColorSpace,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

### init (3)

```swift title="Declaration"
public convenience init(
    data: Data,
    width: Int,
    height: Int,
    format: TextureFormat = RGBAFormat,
    type: TextureDataType = UnsignedByteType,
    colorSpace: ColorSpace = NoColorSpace,
)
```

Creates a data texture backed by raw pixel bytes.

Defined in `Sources/ThreeTextures/Data/DataTexture.swift` and module `ThreeTextures`.

