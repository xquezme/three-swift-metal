---
title: "Data3DTexture"
sidebar_label: "Data3DTexture"
description: "Creates a three-dimensional texture from raw data."
---

```swift title="Declaration"
open class Data3DTexture: Texture
```

Creates a three-dimensional texture from raw data.

```js
const data = new Uint8Array( 4 * 4 * 4 * 4 );
const texture = new THREE.Data3DTexture( data, 4, 4, 4 );
```

```swift
let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 4 * 4))
let texture = Data3DTexture(data, 4, 4, 4)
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

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

Defined in `Sources/ThreeTextures/Data/Data3DTexture.swift` and module `ThreeTextures`.

