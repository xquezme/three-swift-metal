---
title: "UltraHDRLoader"
sidebar_label: "UltraHDRLoader"
description: "Loads UltraHDR images into linear half-float or float data textures."
---

```swift title="Declaration"
open class UltraHDRLoader: Loader
```

Loads UltraHDR images into linear half-float or float data textures.

```js
const loader = new UltraHDRLoader();
const texture = await loader.loadAsync( 'image.ultrahdr' );
```

```swift
let loader = UltraHDRLoader()
let texture = try await loader.loadAsync("image.ultrahdr") as? DataTexture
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

### setDataType

```swift title="Declaration"
public func setDataType(_ value: TextureDataType) -> UltraHDRLoader
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((DataTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading an UltraHDR image from a URL.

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

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) throws -> DataTexture
```

Decodes image data into a linear half-float or float texture.

Defined in `Sources/ThreeLoaders/Textures/UltraHDRLoader.swift` and module `ThreeLoaders`.

