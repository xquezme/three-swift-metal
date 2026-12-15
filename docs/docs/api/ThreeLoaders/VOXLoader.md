---
title: "VOXLoader"
sidebar_label: "VOXLoader"
description: "Loads MagicaVoxel .vox models, palettes, and scene graphs."
---

```swift title="Declaration"
open class VOXLoader: Loader
```

Loads MagicaVoxel `.vox` models, palettes, and scene graphs.

The loader parses the VOX header and chunk stream (`SIZE`, `XYZI`, `RGBA`,
`nTRN`, `nGRP`, `nSHP`), applies the palette, and builds a scene graph from
node chunks. `VOXLoader.buildMesh(_:)` performs greedy meshing into a
`Mesh`, and `VOXLoader.buildData3DTexture(_:)` fills a red-channel
`Data3DTexture`.

```js
const loader = new VOXLoader();
const result = await loader.loadAsync( 'models/vox/monu10.vox' );

scene.add( result.scene.children[ 0 ] );
```

```swift
let loader = VOXLoader()
let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
if let model = result?.scene {
    scene.add(model)
}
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
    _ onLoad: ((VOXResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a VOX file from the given URL.

```js
loader.load( 'model.vox', ( result ) => console.log( result.chunks ) );
```

```swift
loader.load("model.vox") { result in
    print(result.chunks.count)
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

Loads a VOX file asynchronously.

```js
const result = await loader.loadAsync( 'model.vox' );
```

```swift
let result = try await loader.loadAsync("model.vox") as? VOXResult
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> VOXResult
```

Parses VOX bytes and returns chunks and an optional scene graph.

```js
const result = loader.parse( arrayBuffer );
```

```swift
let result = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses VOX data through the untyped `Loader` entry point.

### buildMesh

```swift title="Declaration"
public static func buildMesh(_ chunk: VOXChunk) -> Mesh
```

Builds a greedy-meshed `Mesh` from a voxel chunk.

```js
const mesh = buildMesh( chunk );
```

```swift
let mesh = VOXLoader.buildMesh(chunk)
```

### buildData3DTexture

```swift title="Declaration"
public static func buildData3DTexture(_ chunk: VOXChunk) -> Data3DTexture
```

Builds a red-channel `Data3DTexture` occupancy volume from a voxel chunk.

```js
const texture = buildData3DTexture( chunk );
```

```swift
let texture = VOXLoader.buildData3DTexture(chunk)
```

Defined in `Sources/ThreeLoaders/Models/VOXLoader.swift` and module `ThreeLoaders`.

