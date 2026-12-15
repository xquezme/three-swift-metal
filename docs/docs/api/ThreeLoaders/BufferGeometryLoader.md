---
title: "BufferGeometryLoader"
sidebar_label: "BufferGeometryLoader"
description: "Loads BufferGeometry and InstancedBufferGeometry objects from JSON."
---

```swift title="Declaration"
open class BufferGeometryLoader: Loader
```

Loads `BufferGeometry` and `InstancedBufferGeometry` objects from JSON.

The files are loaded through `FileLoader` and parsed into geometries with their
attributes, indices, morph targets, groups, and bounding spheres.

```js
const loader = new THREE.BufferGeometryLoader();
const geometry = await loader.loadAsync( 'models/json/pressure.json' );
const object = new THREE.Mesh( geometry, new THREE.MeshBasicMaterial() );
scene.add( object );
```

```swift
let loader = BufferGeometryLoader()
let geometry = try await loader.loadAsync("models/json/pressure.json") as? BufferGeometry
let object = Mesh(geometry, MeshBasicMaterial())
scene.add(object)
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

Starts loading a geometry from the given URL.

```js
loader.load( 'models/json/pressure.json', ( geometry ) => console.log( geometry ) );
```

```swift
loader.load("models/json/pressure.json") { geometry in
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

Loads a geometry asynchronously.

```js
const geometry = await loader.loadAsync( 'models/json/pressure.json' );
```

```swift
let geometry = try await loader.loadAsync("models/json/pressure.json") as? BufferGeometry
```

### parse

```swift title="Declaration"
public func parse(_ json: [String: Any]) -> BufferGeometry
```

Parses a serialized geometry JSON dictionary.

```js
const geometry = loader.parse( json );
```

```swift
let geometry = loader.parse(json)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses a serialized geometry through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Data/BufferGeometryLoader.swift` and module `ThreeLoaders`.

