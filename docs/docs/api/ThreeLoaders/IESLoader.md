---
title: "IESLoader"
sidebar_label: "IESLoader"
description: "Loads photometric IES light profile data as a DataTexture."
---

```swift title="Declaration"
open class IESLoader: Loader
```

Loads photometric IES light profile data as a `DataTexture`.

```js
const loader = new IESLoader();
const texture = await loader.loadAsync( 'lights/ies.txt' );
```

```swift
let loader = IESLoader()
let texture = try await loader.loadAsync("lights/ies.txt") as? DataTexture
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

Starts loading an IES file from the given URL.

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
public func parse(_ text: String) -> DataTexture
```

Parses IES text into a `DataTexture`.

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Defined in `Sources/ThreeLoaders/Models/IESLoader.swift` and module `ThreeLoaders`.

