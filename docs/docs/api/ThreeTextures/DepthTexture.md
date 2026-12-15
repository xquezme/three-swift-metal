---
title: "DepthTexture"
sidebar_label: "DepthTexture"
description: "Creates a texture that stores the depth information of a rendering."
---

```swift title="Declaration"
open class DepthTexture: Texture
```

Creates a texture that stores the depth information of a rendering.

```js
const depthTexture = new THREE.DepthTexture( 512, 512 );
depthTexture.compareFunction = THREE.LessEqualCompare;
```

```swift
let depthTexture = DepthTexture(512, 512)
depthTexture.compareFunction = LessEqualCompare
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Int = 0,
    _ height: Int = 0,
    _ type: TextureDataType = UnsignedIntType,
    _ mapping: TextureMapping = UVMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = NearestFilter,
    _ minFilter: TextureFilter = NearestFilter,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ format: TextureFormat = DepthFormat,
    _ depth: Int = 1,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Properties

### compareFunction

```swift title="Declaration"
public var compareFunction: DepthCompareFunction?
```

The depth comparison function used when sampling the texture, if any.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

Defined in `Sources/ThreeTextures/Data/DepthTexture.swift` and module `ThreeTextures`.

