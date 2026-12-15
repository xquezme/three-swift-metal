---
title: "USDLoader"
sidebar_label: "USDLoader"
description: "Loads USD, USDA, and USDZ assets."
---

```swift title="Declaration"
open class USDLoader: Loader
```

Loads USD, USDA, and USDZ assets.

ASCII `.usda` layers and `.usdz` packages are parsed into a group hierarchy
of mesh prims, transforms, and basic `UsdPreviewSurface` materials. Mesh
points, face vertex counts and indices, normals, `primvars:st` UVs, display
colors, inherited `material:binding` relationships, and `xformOp` transforms
are supported. Textures referenced from a USDZ package are decoded from the
archive. Binary `.usdc` crate files are not supported and report a
`LoaderError`.

```js
const loader = new USDLoader();
const model = await loader.loadAsync( 'model.usdz' );
scene.add( model );
```

```swift
let loader = USDLoader()
let model = try await loader.loadAsync("model.usdz")
scene.add(model)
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
    _ onLoad: ((Group) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a USD asset from the given URL.

```js
loader.load( 'model.usdz', ( group ) => scene.add( group ) );
```

```swift
loader.load("model.usdz") { group in
    scene.add(group)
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

Loads a USD asset asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> Group
```

Loads a USD asset asynchronously.

```js
const model = await loader.loadAsync( 'model.usdz' );
```

```swift
let model = try await loader.loadAsync("model.usdz")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> Group
```

Loads a USD asset asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ data: Data, _ path: String = "") throws -> Group
```

Parses USDZ or USDA bytes and returns the composed group.

```js
const group = loader.parse( arrayBuffer, 'models/usd/' );
```

```swift
let group = try loader.parse(data, "models/usd/")
```

### parse (2)

```swift title="Declaration"
public func parse(_ text: String, _ path: String = "") throws -> Group
```

Parses USDA text and returns the composed group.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses USD data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/USDLoader.swift` and module `ThreeLoaders`.

