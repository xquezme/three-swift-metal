---
title: "DataTextureLoader"
sidebar_label: "DataTextureLoader"
description: "Abstract base class for loading binary data texture formats."
---

```swift title="Declaration"
open class DataTextureLoader: Loader
```

Abstract base class for loading binary data texture formats.

Subclasses implement `parse(_:)` and return a `TexData` describing the
decoded pixels and texture parameters.

```js
class MyDataTextureLoader extends THREE.DataTextureLoader {
  parse( buffer ) {
    return { width: 1, height: 1, data: new Uint8Array( 4 ) };
  }
}
```

```swift
final class MyDataTextureLoader: DataTextureLoader {
    override func parse(_ buffer: Data) throws -> TexData {
        TexData(width: 1, height: 1, data: TypedArray.uint8([0, 0, 0, 255]))
    }
}
```

## Nested Types

### TexData

```swift title="Declaration"
public struct TexData: Sendable
```

The decoded result returned by `parse(_:)`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    image: ImageSource? = nil,
    width: Int? = nil,
    height: Int? = nil,
    data: TypedArray? = nil,
    format: TextureFormat? = nil,
    type: TextureDataType? = nil,
    flipY: Bool? = nil,
    wrapS: TextureWrapping? = nil,
    wrapT: TextureWrapping? = nil,
    anisotropy: Int? = nil,
    generateMipmaps: Bool? = nil,
    colorSpace: ColorSpace? = nil,
    magFilter: TextureFilter? = nil,
    minFilter: TextureFilter? = nil,
    mipmaps: [TextureMipmap]? = nil,
    mipmapCount: Int? = nil,
    header: String? = nil,
    gamma: Float? = nil,
    exposure: Float? = nil,
    exrHeader: EXRHeader? = nil
)
```

Creates decoded texture data with optional fields.

#### Properties

##### image

```swift title="Declaration"
public var image: ImageSource?
```

A complete image source, when the decoder produces one directly.

##### width

```swift title="Declaration"
public var width: Int?
```

The width of the base mip level in pixels.

##### height

```swift title="Declaration"
public var height: Int?
```

The height of the base mip level in pixels.

##### data

```swift title="Declaration"
public var data: TypedArray?
```

The decoded pixel data.

##### format

```swift title="Declaration"
public var format: TextureFormat?
```

The pixel format of the decoded data.

##### type

```swift title="Declaration"
public var type: TextureDataType?
```

The component type of the decoded data.

##### flipY

```swift title="Declaration"
public var flipY: Bool?
```

Whether the texture is flipped vertically when uploaded.

##### wrapS

```swift title="Declaration"
public var wrapS: TextureWrapping?
```

The horizontal wrapping mode.

##### wrapT

```swift title="Declaration"
public var wrapT: TextureWrapping?
```

The vertical wrapping mode.

##### anisotropy

```swift title="Declaration"
public var anisotropy: Int?
```

The anisotropic filtering level.

##### generateMipmaps

```swift title="Declaration"
public var generateMipmaps: Bool?
```

Whether the renderer generates mipmaps.

##### colorSpace

```swift title="Declaration"
public var colorSpace: ColorSpace?
```

The color space of the decoded texture.

##### magFilter

```swift title="Declaration"
public var magFilter: TextureFilter?
```

The magnification filter.

##### minFilter

```swift title="Declaration"
public var minFilter: TextureFilter?
```

The minification filter.

##### mipmaps

```swift title="Declaration"
public var mipmaps: [TextureMipmap]?
```

Explicit mipmap levels, when present.

##### mipmapCount

```swift title="Declaration"
public var mipmapCount: Int?
```

The number of mipmap levels in the decoded payload.

##### header

```swift title="Declaration"
public var header: String?
```

The textual format header consumed by the decoder, when reported.

##### gamma

```swift title="Declaration"
public var gamma: Float?
```

The gamma value reported by an RGBE header.

##### exposure

```swift title="Declaration"
public var exposure: Float?
```

The exposure value reported by an RGBE header.

##### exrHeader

```swift title="Declaration"
public var exrHeader: EXRHeader?
```

The structured OpenEXR header, when the decoder is an `EXRLoader`.

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### parse

```swift title="Declaration"
open func parse(_ buffer: Data) throws -> TexData
```

Parses raw texture bytes into texture data.

Subclasses must override this method.

```js
const texData = loader.parse( buffer );
```

```swift
let texData = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses raw texture bytes through the untyped `Loader` entry point.

### createDataTexture

```swift title="Declaration"
public func createDataTexture(_ buffer: Data) throws -> DataTexture
```

Parses the given buffer and returns a configured `DataTexture`.

```js
const texture = loader.createDataTexture( buffer );
```

```swift
let texture = try loader.createDataTexture(data)
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((DataTexture, TexData) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
) -> DataTexture
```

Starts loading a data texture from the given URL and returns the texture object.

```js
const texture = loader.load( 'texture.hdr', ( loaded, texData ) => console.log( texData ) );
```

```swift
let texture = loader.load("texture.hdr") { loaded, texData in
    print(loaded.width, loaded.height)
}
```

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)?,
    _ onProgress: ((Loader.Progress) -> Void)?,
    _ onError: ((Error) -> Void)?
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil
) async throws -> Any
```

Loads a data texture asynchronously.

```js
const texture = await loader.loadAsync( 'texture.hdr' );
```

```swift
let texture = try await loader.loadAsync("texture.hdr") as? DataTexture
```

Defined in `Sources/ThreeLoaders/DataTextureLoader.swift` and module `ThreeLoaders`.

