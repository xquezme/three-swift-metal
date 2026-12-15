---
title: "RenderTargetTexture"
sidebar_label: "RenderTargetTexture"
description: "A lightweight texture descriptor owned by a RenderTarget."
---

```swift title="Declaration"
public final class RenderTargetTexture
```

A lightweight texture descriptor owned by a `RenderTarget`.

Full texture sampling and image sources live in the `ThreeTextures` module;
this descriptor carries the render-target attachment settings available in the core module.

```js
const texture = renderTarget.texture;
texture.magFilter = THREE.NearestFilter;
```

```swift
let texture = renderTarget.texture
texture.magFilter = NearestFilter
```

## Nested Types

### Image

```swift title="Declaration"
public struct Image: Sendable, Equatable
```

The image dimensions of the render target attachment.

```js
const width = renderTarget.texture.image.width;
```

```swift
let width = renderTarget.texture.image.width
```

#### Initializers

##### init

```swift title="Declaration"
public init(width: Int, height: Int, depth: Int = 1)
```

#### Properties

##### width

```swift title="Declaration"
public var width: Int
```

##### height

```swift title="Declaration"
public var height: Int
```

##### depth

```swift title="Declaration"
public var depth: Int
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int, height: Int, depth: Int = 1, isData3DTexture: Bool = false)
```

## Properties

### image

```swift title="Declaration"
public var image: Image
```

The image dimensions of the attachment.

### isData3DTexture

```swift title="Declaration"
public let isData3DTexture: Bool
```

Whether this attachment is backed by 3D texture storage.

### isArrayTexture

```swift title="Declaration"
public var isArrayTexture: Bool = false
```

Whether this attachment is an array texture.

### renderTarget

```swift title="Declaration"
public weak var renderTarget: RenderTarget?
```

The render target that owns this attachment.

### name

```swift title="Declaration"
public var name: String = ""
public var mapping: TextureMapping = .uv
```

### wrapS

```swift title="Declaration"
public var wrapS: TextureWrapping = .clampToEdge
```

### wrapT

```swift title="Declaration"
public var wrapT: TextureWrapping = .clampToEdge
```

### wrapR

```swift title="Declaration"
public var wrapR: TextureWrapping = .clampToEdge
```

### magFilter

```swift title="Declaration"
public var magFilter: TextureFilter = .linear
```

### minFilter

```swift title="Declaration"
public var minFilter: TextureFilter = .linear
```

### format

```swift title="Declaration"
public var format: TextureFormat = .rgba
```

### type

```swift title="Declaration"
public var type: TextureDataType = .unsignedByte
```

### anisotropy

```swift title="Declaration"
public var anisotropy: Int = 1
```

### colorSpace

```swift title="Declaration"
public var colorSpace: ColorSpace = NoColorSpace
```

### generateMipmaps

```swift title="Declaration"
public var generateMipmaps: Bool = false
```

### mipmapsAutoUpdate

```swift title="Declaration"
public var mipmapsAutoUpdate: Bool = true
```

### flipY

```swift title="Declaration"
public var flipY: Bool = false
```

### internalFormat

```swift title="Declaration"
public var internalFormat: String?
```

## Methods

### clone

```swift title="Declaration"
public func clone() -> RenderTargetTexture
```

Returns a copy of this attachment with no render target association.

Defined in `Sources/ThreeCore/RenderTargetTexture.swift` and module `ThreeCore`.

