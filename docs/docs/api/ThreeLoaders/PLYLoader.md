---
title: "PLYLoader"
sidebar_label: "PLYLoader"
description: "Loads PLY geometry from ASCII and binary little- or big-endian files."
---

```swift title="Declaration"
open class PLYLoader: Loader
```

Loads PLY geometry from ASCII and binary little- or big-endian files.

Vertex properties `x`/`y`/`z`, `nx`/`ny`/`nz`, `s`/`t`, and
`red`/`green`/`blue` map to the `position`, `normal`, `uv`, and `color`
attributes. Triangular and quad faces are converted to indices, and
per-face texture coordinates and colors trigger conversion to non-indexed
geometry. Additional properties can be mapped with the mapping setters.

```js
const loader = new PLYLoader();
const geometry = await loader.loadAsync( './models/ply/ascii/dolphins.ply' );
scene.add( new THREE.Mesh( geometry ) );
```

```swift
let loader = PLYLoader()
let geometry = try await loader.loadAsync("models/ply/ascii/dolphins.ply") as? BufferGeometry
scene.add(Mesh(geometry ?? BufferGeometry()))
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### propertyNameMapping

```swift title="Declaration"
public var propertyNameMapping: [String: String] = [:]
```

Maps source property names to standard PLY property names.

### customPropertyMapping

```swift title="Declaration"
public var customPropertyMapping: [String: [String]] = [:]
```

Maps custom attribute names to lists of source property names.

## Methods

### setPropertyNameMapping

```swift title="Declaration"
public func setPropertyNameMapping(_ mapping: [String: String])
```

Sets a mapping from custom property names to standard names.

```js
loader.setPropertyNameMapping( { diffuse_red: 'red', diffuse_green: 'green', diffuse_blue: 'blue' } );
```

```swift
loader.setPropertyNameMapping(["diffuse_red": "red", "diffuse_green": "green", "diffuse_blue": "blue"])
```

### setCustomPropertyNameMapping

```swift title="Declaration"
public func setCustomPropertyNameMapping(_ mapping: [String: [String]])
```

Maps vertex properties to custom buffer attributes.

```js
loader.setCustomPropertyNameMapping( { customAttribute: [ 'custom_property_a', 'custom_property_b' ] } );
```

```swift
loader.setCustomPropertyNameMapping(["customAttribute": ["custom_property_a", "custom_property_b"]])
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((BufferGeometry) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a PLY file from the given URL.

```js
loader.load( 'model.ply', ( geometry ) => console.log( geometry ) );
```

```swift
loader.load("model.ply") { geometry in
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

Loads a PLY file asynchronously.

```js
const geometry = await loader.loadAsync( 'model.ply' );
```

```swift
let geometry = try await loader.loadAsync("model.ply") as? BufferGeometry
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses PLY bytes and returns the resulting geometry.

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

Parses ASCII PLY text and returns the resulting geometry.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses PLY data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/PLYLoader.swift` and module `ThreeLoaders`.

