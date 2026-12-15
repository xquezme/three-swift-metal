---
title: "LWOLoader"
sidebar_label: "LWOLoader"
description: "Loads LightWave Object files in LWO2 and LWO3 formats."
---

```swift title="Declaration"
open class LWOLoader: Loader
```

Loads LightWave Object files in LWO2 and LWO3 formats.

```js
const loader = new LWOLoader();
const { meshes, materials } = await loader.loadAsync( 'model.lwo' );
```

```swift
let loader = LWOLoader()
let result = try await loader.loadAsync("model.lwo") as? LWOLoadResult
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((LWOLoadResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading an LWO file from the given URL.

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
public func parse(_ iffBuffer: Data, path: String, modelName: String) -> LWOLoadResult
```

Parses raw LWO bytes into meshes and materials.

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses raw LWO bytes with an empty path and model name.

Defined in `Sources/ThreeLoaders/Models/LWOLoader.swift` and module `ThreeLoaders`.

