---
title: "CubeDepthTexture"
sidebar_label: "CubeDepthTexture"
description: "A cube depth texture that stores depth information for each cube face."
---

```swift title="Declaration"
open class CubeDepthTexture: DepthTexture
```

A cube depth texture that stores depth information for each cube face.

This texture is used for point light shadows.

```js
const depthTexture = new THREE.CubeDepthTexture( 512 );
```

```swift
let depthTexture = CubeDepthTexture(512)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ size: Int = 0,
    _ type: TextureDataType = UnsignedIntType,
    _ mapping: TextureMapping = CubeReflectionMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = NearestFilter,
    _ minFilter: TextureFilter = NearestFilter,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ format: TextureFormat = DepthFormat,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Properties

### isCubeTexture

```swift title="Declaration"
nonisolated public var isCubeTexture: Bool
```

Whether this texture is a cube texture.

### images

```swift title="Declaration"
public var images: [ImageSource]
```

An alias for `image` holding the six face descriptors.

Defined in `Sources/ThreeTextures/Data/CubeDepthTexture.swift` and module `ThreeTextures`.

