---
title: "ColladaLoader"
sidebar_label: "ColladaLoader"
description: "Loads Collada .dae documents."
---

```swift title="Declaration"
open class ColladaLoader: Loader
```

Loads Collada `.dae` documents.

The loader parses XML with `XMLParser`, builds triangle and polylist mesh
geometry with positions, normals, UV sets, and vertex colors, resolves
material and effect colors from `profile_COMMON`, and composes the visual
scene hierarchy with node transforms. `up_axis` and `unit` metadata are
applied to the returned scene group. Animation clips, controllers/skinning,
cameras, lights, and texture image decoding are not composed; texture image
paths are recorded on material `userData`.

```js
const loader = new ColladaLoader();
const result = await loader.loadAsync( 'models/collada/elf/elf.dae' );
scene.add( result.scene );
```

```swift
let loader = ColladaLoader()
let result = try await loader.loadAsync("models/collada/elf/elf.dae")
scene.add(result.scene)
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
    _ onLoad: ((ColladaResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a Collada document from the given URL.

```js
loader.load( 'model.dae', ( result ) => scene.add( result.scene ) );
```

```swift
loader.load("model.dae") { result in
    scene.add(result.scene)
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

Loads a Collada document asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> ColladaResult
```

Loads a Collada document asynchronously.

```js
const result = await loader.loadAsync( 'model.dae' );
```

```swift
let result = try await loader.loadAsync("model.dae")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> ColladaResult
```

Loads a Collada document asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ text: String, _ path: String = "") throws -> ColladaResult
```

Parses a Collada XML string and returns the composed result.

```js
const result = loader.parse( text, 'models/collada/' );
```

```swift
let result = try loader.parse(text, "models/collada/")
```

### parse (2)

```swift title="Declaration"
public func parse(_ data: Data, _ path: String = "") throws -> ColladaResult
```

Parses Collada XML bytes and returns the composed result.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses Collada data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/ColladaLoader.swift` and module `ThreeLoaders`.

