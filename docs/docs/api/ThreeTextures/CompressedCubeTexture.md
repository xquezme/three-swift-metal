---
title: "CompressedCubeTexture"
sidebar_label: "CompressedCubeTexture"
description: "Creates a cube texture based on data in compressed form."
---

```swift title="Declaration"
open class CompressedCubeTexture: CompressedTexture
```

Creates a cube texture based on data in compressed form.

Each face is supplied as a `CompressedTexture` holding the face mipmaps.

```js
const texture = new THREE.CompressedCubeTexture( faceTextures, format, type );
```

```swift
let texture = CompressedCubeTexture(faceTextures, format, type)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ images: [CompressedTexture] = [],
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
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

### faces

```swift title="Declaration"
public var faces: [CompressedTexture]
```

The compressed face textures.

Defined in `Sources/ThreeTextures/Data/CompressedCubeTexture.swift` and module `ThreeTextures`.

