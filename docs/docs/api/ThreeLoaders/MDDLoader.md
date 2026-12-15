---
title: "MDDLoader"
sidebar_label: "MDDLoader"
description: "A loader for the MDD animation format."
---

```swift title="Declaration"
open class MDDLoader: Loader
```

A loader for the MDD animation format.

```js
const loader = new MDDLoader();
const result = await loader.loadAsync( 'models/mdd/cube.mdd' );
```

```swift
let loader = MDDLoader()
let result = try await loader.loadAsync("models/mdd/cube.mdd") as! MDDLoaderResult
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
    _ onLoad: ((MDDLoaderResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads an MDD file from a URL.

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

Loads an MDD file asynchronously.

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> MDDLoaderResult
```

Parses big-endian MDD data into morph targets and an animation clip.

Defined in `Sources/ThreeLoaders/Models/MDDLoader.swift` and module `ThreeLoaders`.

