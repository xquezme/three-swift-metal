---
title: "CubeTexture"
sidebar_label: "CubeTexture"
description: "Creates a cube texture made up of six images."
---

```swift title="Declaration"
open class CubeTexture: Texture
```

Creates a cube texture made up of six images.

```js
const loader = new THREE.CubeTextureLoader();
loader.setPath( 'textures/cube/pisa/' );
const textureCube = loader.load( [
    'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png'
] );
```

```swift
let faces = faceImages.map { ImageSource.cgImage($0) }
let textureCube = CubeTexture(faces)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ images: [ImageSource] = [],
    _ mapping: TextureMapping = CubeReflectionMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = LinearFilter,
    _ minFilter: TextureFilter = LinearMipmapLinearFilter,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ colorSpace: ColorSpace = NoColorSpace,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Properties

### images

```swift title="Declaration"
public var images: [ImageSource]
```

An alias for `image` holding the six face images.

Defined in `Sources/ThreeTextures/Core/CubeTexture.swift` and module `ThreeTextures`.

