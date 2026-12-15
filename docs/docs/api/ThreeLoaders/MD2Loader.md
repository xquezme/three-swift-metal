---
title: "MD2Loader"
sidebar_label: "MD2Loader"
description: "Loads Quake II MD2 animated meshes."
---

```swift title="Declaration"
open class MD2Loader: Loader
```

Loads Quake II MD2 animated meshes.

The loader builds a non-indexed `BufferGeometry` with `position`, `normal`,
and `uv` attributes. Every frame is stored as a morph target named after
the frame, `morphTargetsRelative` is `false`, and the geometry exposes
animation clips created from the frame sequence at 10 frames per second.

```js
const loader = new MD2Loader();
const geometry = await loader.loadAsync( './models/md2/ogro/ogro.md2' );

const animations = geometry.animations;
```

```swift
let loader = MD2Loader()
let geometry = try await loader.loadAsync("models/md2/ogro/ogro.md2") as? BufferGeometry
let animations = geometry?.animations ?? []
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

Starts loading an MD2 file from the given URL.

```js
loader.load( 'model.md2', ( geometry ) => console.log( geometry ) );
```

```swift
loader.load("model.md2") { geometry in
    print(geometry.attributes.keys)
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

Loads an MD2 file asynchronously.

```js
const geometry = await loader.loadAsync( 'model.md2' );
```

```swift
let geometry = try await loader.loadAsync("model.md2") as? BufferGeometry
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses MD2 bytes and returns the resulting geometry.

```js
const geometry = loader.parse( arrayBuffer );
```

```swift
let geometry = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses MD2 data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/MD2Loader.swift` and module `ThreeLoaders`.

