---
title: "KTX2Loader"
sidebar_label: "KTX2Loader"
description: "Loads KTX2 textures into CompressedTexture objects."
---

```swift title="Declaration"
open class KTX2Loader: Loader
```

Loads KTX2 textures into `CompressedTexture` objects.

The container is parsed with the `ThreeCodecs` KTX2 reader. Uncompressed
RGBA8, RGB8, RG8, R8, BGRA8, and 32-bit float formats are copied into
`CompressedTexture` mipmaps, with sRGB variants setting `SRGBColorSpace`.
Basis Universal (ETC1S/UASTC) supercompression and unsupported Vulkan
formats fail with typed `KTX2LoaderError` values.

```js
const loader = new KTX2Loader();
const texture = await loader.loadAsync( 'textures/checker.ktx2' );
```

```swift
let loader = KTX2Loader()
let texture = try await loader.loadAsync("textures/checker.ktx2")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### workerLimit

```swift title="Declaration"
public var workerLimit: Int = 4
```

The maximum number of worker tasks used for decoding.

## Methods

### setWorkerLimit

```swift title="Declaration"
public func setWorkerLimit(_ workerLimit: Int) -> Self
```

Sets the maximum number of decoding workers.

```js
loader.setWorkerLimit( 2 );
```

```swift
loader.setWorkerLimit(2)
```

### dispose

```swift title="Declaration"
public func dispose()
```

Releases cached decoder resources.

```js
loader.dispose();
```

```swift
loader.dispose()
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((CompressedTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
) -> CompressedTexture
```

Starts loading a KTX2 texture from the given URL.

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
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads a KTX2 texture asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> CompressedTexture
```

Loads a KTX2 texture asynchronously.

```js
const texture = await loader.loadAsync( 'texture.ktx2' );
```

```swift
let texture = try await loader.loadAsync("texture.ktx2")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> CompressedTexture
```

Loads a KTX2 texture asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) throws -> CompressedTexture
```

Parses KTX2 bytes and returns the decoded compressed texture.

```js
const texture = loader.parse( buffer );
```

```swift
let texture = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
public func parse(_ buffer: Data, loadMipmaps: Bool) throws -> CompressedTexture
```

Parses KTX2 bytes and returns the decoded compressed texture.

Pass `loadMipmaps: false` to keep only the base level.

### parse (3)

```swift title="Declaration"
public func parse(
    _ buffer: Data,
    onLoad: ((CompressedTexture) -> Void)?,
    onError: ((Error) -> Void)?,
)
```

Parses KTX2 bytes and reports the result through callbacks.

```js
loader.parse( buffer, ( texture ) => console.log( texture ), onError );
```

```swift
loader.parse(data, onLoad: { texture in
    print(texture.width, texture.height)
}, onError: { error in
    print(error.localizedDescription)
})
```

### parse (4)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses KTX2 data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Textures/KTX2Loader.swift` and module `ThreeLoaders`.

