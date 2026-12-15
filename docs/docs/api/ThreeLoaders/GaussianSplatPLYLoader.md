---
title: "GaussianSplatPLYLoader"
sidebar_label: "GaussianSplatPLYLoader"
description: "A loader for Gaussian splat PLY files, such as those exported by the"
---

```swift title="Declaration"
open class GaussianSplatPLYLoader: Loader
```

A loader for Gaussian splat PLY files, such as those exported by the
GraphDECO/INRIA 3D Gaussian Splatting implementation.

```js
const loader = new GaussianSplatPLYLoader();
const geometry = await loader.loadAsync( './models/gsplat/point_cloud.ply' );
```

```swift
let loader = GaussianSplatPLYLoader()
let geometry = try await loader.loadAsync("models/gsplat/point_cloud.ply") as! BufferGeometry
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

Loads Gaussian splat PLY data from a URL.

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

Loads Gaussian splat PLY data asynchronously.

### parse

```swift title="Declaration"
public func parse(_ text: String) throws -> BufferGeometry
```

Parses PLY text into Gaussian splat geometry.

### parse (2)

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses binary PLY data into Gaussian splat geometry.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Defined in `Sources/ThreeLoaders/Core/GaussianSplatPLYLoader.swift` and module `ThreeLoaders`.

