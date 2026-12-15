---
title: "SPLATLoader"
sidebar_label: "SPLATLoader"
description: "Loads fixed-width .splat Gaussian splat files into geometry."
---

```swift title="Declaration"
open class SPLATLoader: Loader
```

Loads fixed-width `.splat` Gaussian splat files into geometry.

```js
const loader = new SPLATLoader();
const geometry = await loader.loadAsync( 'models/example.splat' );
scene.add( new THREE.GaussianSplat( geometry ) );
```

```swift
let loader = SPLATLoader()
let geometry = try await loader.loadAsync("models/example.splat") as? BufferGeometry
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

Starts loading a `.splat` file from the given URL.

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

Parses fixed-width `.splat` data into Gaussian splat geometry.

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses splat data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Core/SPLATLoader.swift` and module `ThreeLoaders`.

