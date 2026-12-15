---
title: "FBXLoader"
sidebar_label: "FBXLoader"
description: "A loader for the FBX format."
---

```swift title="Declaration"
open class FBXLoader: Loader
```

A loader for the FBX format.

Binary FBX version 6400 and later and ASCII FBX version 7000 and later are
supported. The loader parses object connections, model hierarchy, mesh
geometry with polygon triangulation, normals, UV sets, vertex colors,
material indices, `MeshStandardMaterial` parameters, texture file metadata,
and transform animation curves. Skinning clusters, morph targets, and NURBS
geometry are not converted.

```js
const loader = new FBXLoader();
const object = await loader.loadAsync( 'models/fbx/stanford-bunny.fbx' );
scene.add( object );
```

```swift
let loader = FBXLoader()
let object = try await loader.loadAsync("models/fbx/stanford-bunny.fbx")
scene.add(object)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### trimAnimationClips

```swift title="Declaration"
public var trimAnimationClips: Bool = false
```

Whether animation clips are trimmed to their animation stack range.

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

Starts loading an FBX file from the given URL.

```js
loader.load( 'model.fbx', ( group ) => scene.add( group ) );
```

```swift
loader.load("model.fbx") { group in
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

Loads an FBX file asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> Group
```

Loads an FBX file asynchronously.

```js
const object = await loader.loadAsync( 'model.fbx' );
```

```swift
let object = try await loader.loadAsync("model.fbx")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> Group
```

Loads an FBX file asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ data: Data, _ path: String = "") throws -> Group
```

Parses FBX bytes and returns the resulting group.

```js
const object = loader.parse( arrayBuffer, 'models/fbx/' );
```

```swift
let object = try loader.parse(data, "models/fbx/")
```

### parse (2)

```swift title="Declaration"
public func parse(_ text: String, _ path: String = "") throws -> Group
```

Parses ASCII FBX text and returns the resulting group.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses FBX data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/FBXLoader.swift` and module `ThreeLoaders`.

