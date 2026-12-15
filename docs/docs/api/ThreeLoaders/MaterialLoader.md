---
title: "MaterialLoader"
sidebar_label: "MaterialLoader"
description: "Loads materials from JSON."
---

```swift title="Declaration"
open class MaterialLoader: Loader
```

Loads materials from JSON.

The files are loaded through `FileLoader`, materials are created through the
`Materials` registry and custom geometry registration, and `textures` must be
injected with `setTextures(_:)` before parsing.

```js
const loader = new THREE.MaterialLoader();
const material = await loader.loadAsync( 'material.json' );
```

```swift
let loader = MaterialLoader()
let material = try await loader.loadAsync("material.json") as? Material
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### textures

```swift title="Declaration"
public var textures: [String: Texture] = [:]
```

Textures referenced by material properties, keyed by UUID.

## Methods

### setTextures

```swift title="Declaration"
public func setTextures(_ value: [String: Texture]) -> Self
```

Sets the texture dictionary used to resolve material texture UUIDs.

```js
loader.setTextures( { 'texture-uuid': texture } );
```

```swift
loader.setTextures(["texture-uuid": texture])
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Material) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a material from the given URL.

```js
loader.load( 'material.json', ( material ) => console.log( material.type ) );
```

```swift
loader.load("material.json") { material in
    print(material.type)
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

Loads a material asynchronously.

```js
const material = await loader.loadAsync( 'material.json' );
```

```swift
let material = try await loader.loadAsync("material.json") as? Material
```

### parse

```swift title="Declaration"
public func parse(_ json: [String: Any]) -> Material
```

Parses a serialized material JSON dictionary.

```js
const material = loader.parse( json );
```

```swift
let material = loader.parse(json)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses a serialized material through the untyped `Loader` entry point.

### createMaterialFromType

```swift title="Declaration"
public func createMaterialFromType(_ type: String) -> Material
```

Creates a material for the given Three.js type name.

```js
const material = loader.createMaterialFromType( 'MeshStandardMaterial' );
```

```swift
let material = loader.createMaterialFromType("MeshStandardMaterial")
```

### createMaterialFromType (2)

```swift title="Declaration"
public static func createMaterialFromType(_ type: String) -> Material
```

Creates a material for the given Three.js type name.

```js
const material = THREE.MaterialLoader.createMaterialFromType( 'MeshBasicMaterial' );
```

```swift
let material = MaterialLoader.createMaterialFromType("MeshBasicMaterial")
```

### registerMaterial

```swift title="Declaration"
public static func registerMaterial(_ type: String, _ materialClass: Material.Type)
```

Registers a custom material type for deserialization.

```js
THREE.MaterialLoader.registerMaterial( 'MyMaterial', MyMaterial );
```

```swift
MaterialLoader.registerMaterial("MyMaterial", MyMaterial.self)
```

Defined in `Sources/ThreeLoaders/Materials/MaterialLoader.swift` and module `ThreeLoaders`.

