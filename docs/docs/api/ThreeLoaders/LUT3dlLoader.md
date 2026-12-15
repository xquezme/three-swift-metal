---
title: "LUT3dlLoader"
sidebar_label: "LUT3dlLoader"
description: "Loads 3DL LUT files."
---

```swift title="Declaration"
open class LUT3dlLoader: Loader
```

Loads 3DL LUT files.

```js
const loader = new LUT3dlLoader();
const map = await loader.loadAsync( 'luts/Presetpro-Cinematic.3dl' );
```

```swift
let loader = LUT3dlLoader()
let map = try await loader.loadAsync("luts/Presetpro-Cinematic.3dl") as? LUT3dlResult
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### type

```swift title="Declaration"
public var type: TextureDataType = UnsignedByteType
```

The texture data type. Use `UnsignedByteType` or `FloatType`.

## Methods

### setType

```swift title="Declaration"
public func setType(_ type: TextureDataType) -> Self
```

Sets the texture data type.

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((LUT3dlResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads a 3DL LUT from a URL.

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

### parse

```swift title="Declaration"
public func parse(_ input: String) throws -> LUT3dlResult
```

Parses 3DL text into a 3D LUT.

Defined in `Sources/ThreeLoaders/Textures/LUT3dlLoader.swift` and module `ThreeLoaders`.

