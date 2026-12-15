---
title: "KSPLATLoader"
sidebar_label: "KSPLATLoader"
description: "Loads Gaussian Splats3D .ksplat files into Gaussian splat geometry."
---

```swift title="Declaration"
open class KSPLATLoader: Loader
```

Loads Gaussian Splats3D `.ksplat` files into Gaussian splat geometry.

```js
const loader = new KSPLATLoader();
const geometry = await loader.loadAsync( 'models/example.ksplat' );
```

```swift
let loader = KSPLATLoader()
let geometry = try await loader.loadAsync("models/example.ksplat") as? BufferGeometry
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
    _ onLoad: ((BufferGeometry) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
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

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses `.ksplat` binary data into Gaussian splat geometry.

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Defined in `Sources/ThreeLoaders/Core/KSPLATLoader.swift` and module `ThreeLoaders`.

