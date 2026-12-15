---
title: "CompressedArrayTexture"
sidebar_label: "CompressedArrayTexture"
description: "Creates a two-dimensional array texture based on data in compressed form."
---

```swift title="Declaration"
open class CompressedArrayTexture: CompressedTexture
```

Creates a two-dimensional array texture based on data in compressed form.

```js
const texture = new THREE.CompressedArrayTexture( mipmaps, width, height, depth, format, type );
```

```swift
let texture = CompressedArrayTexture(mipmaps, width, height, depth, format, type)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ mipmaps: [TextureMipmap] = [],
    _ width: Int = 0,
    _ height: Int = 0,
    _ depth: Int = 0,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Properties

### wrapR

```swift title="Declaration"
public var wrapR: TextureWrapping = ClampToEdgeWrapping
```

How the texture is wrapped in the depth direction.

### layerUpdates

```swift title="Declaration"
public var layerUpdates: Set<Int> = []
```

A set of layer indices that need to be updated.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

### addLayerUpdate

```swift title="Declaration"
public func addLayerUpdate(_ layerIndex: Int)
```

Describes that a specific layer of the texture needs to be updated.

### clearLayerUpdates

```swift title="Declaration"
public func clearLayerUpdates()
```

Resets the layer updates registry.

Defined in `Sources/ThreeTextures/Data/CompressedArrayTexture.swift` and module `ThreeTextures`.

