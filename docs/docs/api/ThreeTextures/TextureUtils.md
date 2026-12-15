---
title: "TextureUtils"
sidebar_label: "TextureUtils"
description: "Utility functions for texture transforms and byte size calculations."
---

```swift title="Declaration"
public enum TextureUtils
```

Utility functions for texture transforms and byte size calculations.

```js
THREE.TextureUtils.contain( texture, aspect );
```

```swift
TextureUtils.contain(texture, aspect: aspect)
```

## Methods

### contain

```swift title="Declaration"
public static func contain(_ texture: Texture, aspect: CGFloat) -> Texture
```

Scales the texture as large as possible within its surface without cropping or stretching.

### cover

```swift title="Declaration"
public static func cover(_ texture: Texture, aspect: CGFloat) -> Texture
```

Scales the texture to the smallest possible size to fill the surface without empty space.

### fill

```swift title="Declaration"
public static func fill(_ texture: Texture) -> Texture
```

Configures the texture to the default identity transformation.

### getByteLength

```swift title="Declaration"
public static func getByteLength(
    width: Int,
    height: Int,
    format: TextureFormat,
    type: TextureDataType,
) throws -> Int
```

Determines how many bytes are needed to represent the texture.

Defined in `Sources/ThreeTextures/Utilities/TextureUtils.swift` and module `ThreeTextures`.

