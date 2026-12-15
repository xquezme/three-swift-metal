---
title: "JXLLoader"
sidebar_label: "JXLLoader"
description: "Loads JPEG XL images into linear half-float data textures."
---

```swift title="Declaration"
open class JXLLoader: Loader
```

Loads JPEG XL images into linear half-float data textures.

```js
const loader = new JXLLoader();
const texture = await loader.loadAsync( 'image.jxl' );
```

```swift
let loader = JXLLoader()
let texture = try await loader.loadAsync("image.jxl") as? DataTexture
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### type

```swift title="Declaration"
public var type: TextureDataType = HalfFloatType
```

The texture data type. Defaults to `HalfFloatType`.

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((DataTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a JXL file from the given URL.

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ buffer: Data) async throws -> DataTexture
```

Parses image bytes and returns a half-float RGBA data texture.

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) throws -> DataTexture
```

Parses image bytes synchronously using the platform image decoder.

Defined in `Sources/ThreeLoaders/Models/JXLLoader.swift` and module `ThreeLoaders`.

