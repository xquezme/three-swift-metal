---
title: "STLLoader"
sidebar_label: "STLLoader"
description: "Loads STL geometry from ASCII or binary files."
---

```swift title="Declaration"
open class STLLoader: Loader
```

Loads STL geometry from ASCII or binary files.

The loader returns a non-indexed `BufferGeometry` with `position` and
`normal` attributes. Binary files using the "Magics" header color extension
also produce a `color` attribute and expose `hasColors` and `alpha` on the
geometry. ASCII files containing multiple solids add one geometry group per
solid and store the solid names in `userData["groupNames"]`.

```js
const loader = new STLLoader();
const geometry = await loader.loadAsync( 'models/stl/slotted_disk.stl' );
scene.add( new THREE.Mesh( geometry ) );
```

```swift
let loader = STLLoader()
let geometry = try await loader.loadAsync("models/stl/slotted_disk.stl") as? BufferGeometry
scene.add(Mesh(geometry ?? BufferGeometry()))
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

Starts loading an STL file from the given URL.

```js
loader.load( 'model.stl', ( geometry ) => console.log( geometry ) );
```

```swift
loader.load("model.stl") { geometry in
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

Loads an STL file asynchronously.

```js
const geometry = await loader.loadAsync( 'model.stl' );
```

```swift
let geometry = try await loader.loadAsync("model.stl") as? BufferGeometry
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses binary or ASCII STL bytes and returns the resulting geometry.

```js
const geometry = loader.parse( arrayBuffer );
```

```swift
let geometry = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
public func parse(_ text: String) throws -> BufferGeometry
```

Parses ASCII STL text and returns the resulting geometry.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses STL data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/STLLoader.swift` and module `ThreeLoaders`.

