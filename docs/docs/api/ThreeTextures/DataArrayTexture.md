---
title: "DataArrayTexture"
sidebar_label: "DataArrayTexture"
description: "Creates an array of textures directly from raw buffer data."
---

```swift title="Declaration"
open class DataArrayTexture: Texture
```

Creates an array of textures directly from raw buffer data.

```js
const data = new Uint8Array( 4 * 4 * 8 * 4 );
const texture = new THREE.DataArrayTexture( data, 4, 4, 8 );
```

```swift
let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 8 * 4))
let texture = DataArrayTexture(data, 4, 4, 8)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ data: TypedArray? = nil,
    _ width: Int = 1,
    _ height: Int = 1,
    _ depth: Int = 1,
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

Defined in `Sources/ThreeTextures/Data/DataArrayTexture.swift` and module `ThreeTextures`.

