---
title: "MaterialXLoader"
sidebar_label: "MaterialXLoader"
description: "A loader for MaterialX documents and .mtlx.zip archives."
---

```swift title="Declaration"
open class MaterialXLoader: Loader
```

A loader for MaterialX documents and `.mtlx.zip` archives.

```js
const loader = new MaterialXLoader().setPath( SAMPLE_PATH );
const { materials } = await loader.loadAsync( 'standard_surface_brass_tiled.mtlx' );
```

```swift
let loader = MaterialXLoader()
loader.setPath("materials/")
let result = try await loader.loadAsync("standard_surface_brass_tiled.mtlx")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

Creates a MaterialX loader.

## Methods

### dispose

```swift title="Declaration"
public func dispose() -> MaterialXLoader
```

Releases resources owned by the last loaded archive.

```js
loader.dispose();
```

```swift
loader.dispose()
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((MaterialXParseResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
    options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
)
```

Starts loading a MaterialX document from a URL.

```js
loader.load( 'brass.mtlx', ( result ) => { console.log( result.materials ); } );
```

```swift
loader.load("brass.mtlx") { result in print(result.materials) }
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
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)? = nil,
    options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
) async throws -> MaterialXParseResult
```

Loads a MaterialX document asynchronously.

```js
const result = await loader.loadAsync( 'brass.mtlx' );
```

```swift
let result = try await loader.loadAsync("brass.mtlx")
```

### loadAsync (2)

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

### parseBuffer

```swift title="Declaration"
public func parseBuffer(
    _ data: Data,
    _ url: String = "",
    options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
) throws -> MaterialXParseResult
```

Parses raw MaterialX bytes or a `.mtlx.zip` archive.

```js
const result = loader.parseBuffer( data, 'materials/brass.mtlx' );
```

```swift
let result = try loader.parseBuffer(data, "materials/brass.mtlx")
```

### parse

```swift title="Declaration"
public func parse(
    _ text: String,
    options: MaterialXLoaderOptions = MaterialXLoaderOptions(),
) throws -> MaterialXParseResult
```

Parses MaterialX text into materials and diagnostics.

```js
const { materials, errors } = loader.parse( text );
```

```swift
let result = try loader.parse(text)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXLoader.swift` and module `ThreeLoaders`.

