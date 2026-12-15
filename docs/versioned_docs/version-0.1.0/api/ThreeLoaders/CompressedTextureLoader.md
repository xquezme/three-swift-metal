---
title: "CompressedTextureLoader"
sidebar_label: "CompressedTextureLoader"
description: "Abstract base class for loading compressed texture formats."
---

```swift title="Declaration"
open class CompressedTextureLoader: Loader
```

Abstract base class for loading compressed texture formats.

Subclasses implement `parse(_:_:)` and return a `TexData` describing the
decoded compressed mipmaps. The base loader handles single-image and
six-face cube texture inputs.

```js
class MyCompressedTextureLoader extends THREE.CompressedTextureLoader {
  parse( buffer, loadMipmaps ) {
    return { width: 1, height: 1, mipmapCount: 1, mipmaps: [ { data: buffer, width: 1, height: 1 } ], format: THREE.RGBAFormat };
  }
}
```

```swift
final class MyCompressedTextureLoader: CompressedTextureLoader {
    override func parse(_ buffer: Data, _ loadMipmaps: Bool) throws -> TexData {
        let mipmap = TextureMipmap(data: TypedArray.uint8([0, 0, 0, 255]), width: 1, height: 1)
        return TexData(width: 1, height: 1, mipmapCount: 1, mipmaps: [mipmap], format: RGBAFormat)
    }
}
```

## Nested Types

### TexData

```swift title="Declaration"
public struct TexData: Sendable
```

The decoded result returned by `parse(_:_:)`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    width: Int = 0,
    height: Int = 0,
    isCubemap: Bool = false,
    mipmapCount: Int = 1,
    mipmaps: [TextureMipmap] = [],
    format: TextureFormat = RGBAFormat
)
```

Creates decoded compressed texture data.

#### Properties

##### width

```swift title="Declaration"
public var width: Int
```

The width of the base mip level in pixels.

##### height

```swift title="Declaration"
public var height: Int
```

The height of the base mip level in pixels.

##### isCubemap

```swift title="Declaration"
public var isCubemap: Bool
```

Whether the decoded data represent a cubemap.

##### mipmapCount

```swift title="Declaration"
public var mipmapCount: Int
```

The number of mipmap levels per image or face.

##### mipmaps

```swift title="Declaration"
public var mipmaps: [TextureMipmap]
```

The decoded mipmaps.

##### format

```swift title="Declaration"
public var format: TextureFormat
```

The pixel format of the compressed data.

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### parse

```swift title="Declaration"
open func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData
```

Parses raw compressed texture bytes into texture data.

Subclasses must override this method.

```js
const texData = loader.parse( buffer, true );
```

```swift
let texData = try loader.parse(data, true)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses raw compressed texture bytes through the untyped `Loader` entry point.

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((CompressedTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
) -> CompressedTexture
```

Starts loading a compressed texture from the given URL and returns the texture object.

```js
const texture = loader.load( 'texture.ktx2', ( loaded ) => console.log( loaded ) );
```

```swift
let texture = loader.load("texture.ktx2") { loaded in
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

### load (3)

```swift title="Declaration"
public func load(
    _ urls: [String],
    _ onLoad: ((CompressedTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
) -> CompressedTexture
```

Starts loading a six-face compressed cube texture from face URLs.

```js
const texture = loader.load( [ 'px.ktx2', 'nx.ktx2', 'py.ktx2', 'ny.ktx2', 'pz.ktx2', 'nz.ktx2' ] );
```

```swift
let texture = loader.load(["px.ktx2", "nx.ktx2", "py.ktx2", "ny.ktx2", "pz.ktx2", "nz.ktx2"])
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil
) async throws -> Any
```

Loads a compressed texture asynchronously.

```js
const texture = await loader.loadAsync( 'texture.ktx2' );
```

```swift
let texture = try await loader.loadAsync("texture.ktx2") as? CompressedTexture
```

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(
    _ urls: [String],
    _ onProgress: ((Loader.Progress) -> Void)? = nil
) async throws -> CompressedTexture
```

Loads a six-face compressed cube texture asynchronously.

Defined in `Sources/ThreeLoaders/CompressedTextureLoader.swift` and module `ThreeLoaders`.

