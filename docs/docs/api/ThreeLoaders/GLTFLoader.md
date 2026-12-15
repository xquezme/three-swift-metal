---
title: "GLTFLoader"
sidebar_label: "GLTFLoader"
description: "A loader for the glTF 2.0 asset format."
---

```swift title="Declaration"
open class GLTFLoader: Loader
```

A loader for the glTF 2.0 asset format.

`GLTFLoader` accepts JSON `.gltf` files and binary `.glb` containers. It
supports embedded data URIs, GLB binary chunks, and external buffers and
images resolved relative to the supplied path or `resourcePath`. Meshes,
PBR materials, textures, cameras, punctual lights, skins, and animations are
converted into ThreeSwift scene objects.

Supported extensions are `KHR_materials_unlit`,
`KHR_materials_emissive_strength`, `KHR_texture_transform`,
`KHR_lights_punctual`, and `KHR_mesh_quantization`.
`KHR_draco_mesh_compression`, `EXT_meshopt_compression`, and
`KHR_texture_basisu` use decoders supplied with `setDRACOLoader(_:)`,
`setMeshoptDecoder(_:)`, and `setKTX2Loader(_:)`; required extensions
without a configured decoder fail with `GLTFError.unsupportedExtension`.

```js
const loader = new GLTFLoader();
const gltf = await loader.loadAsync( 'models/gltf/duck/duck.gltf' );
scene.add( gltf.scene );
```

```swift
let loader = GLTFLoader()
let gltf = try await loader.loadAsync("models/gltf/duck/duck.gltf")
scene.add(gltf.scene)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### dracoLoader

```swift title="Declaration"
public var dracoLoader: DRACOLoader?
```

The Draco loader used for `KHR_draco_mesh_compression` primitives.

### ktx2Loader

```swift title="Declaration"
public var ktx2Loader: KTX2Loader?
```

The KTX2 loader used for `KHR_texture_basisu` textures.

### meshoptDecoder

```swift title="Declaration"
public var meshoptDecoder: MeshoptDecoder?
```

The meshoptimizer decoder used for `EXT_meshopt_compression` buffer views.

## Methods

### register

```swift title="Declaration"
public func register(
    _ factory: @escaping (GLTFParser) -> any GLTFLoaderExtension
) -> Self
```

Registers a glTF loader extension plugin.

```js
loader.register( ( parser ) => new GLTFGaussianSplatLoaderExtension( parser ) );
```

```swift
loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
```

### setDRACOLoader

```swift title="Declaration"
public func setDRACOLoader(_ dracoLoader: DRACOLoader?) -> Self
```

Sets the Draco loader used for compressed mesh primitives.

```js
loader.setDRACOLoader( dracoLoader );
```

```swift
loader.setDRACOLoader(dracoLoader)
```

### setKTX2Loader

```swift title="Declaration"
public func setKTX2Loader(_ ktx2Loader: KTX2Loader?) -> Self
```

Sets the KTX2 loader used for Basis texture extensions.

```js
loader.setKTX2Loader( ktx2Loader );
```

```swift
loader.setKTX2Loader(ktx2Loader)
```

### setMeshoptDecoder

```swift title="Declaration"
public func setMeshoptDecoder(_ meshoptDecoder: MeshoptDecoder?) -> Self
```

Sets the meshoptimizer decoder used for compressed buffer views.

```js
loader.setMeshoptDecoder( MeshoptDecoder );
```

```swift
loader.setMeshoptDecoder(MeshoptDecoder.shared)
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((GLTF) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a glTF asset from the given URL.

```js
loader.load( 'models/duck.gltf', ( gltf ) => scene.add( gltf.scene ) );
```

```swift
loader.load("models/duck.gltf") { gltf in
    scene.add(gltf.scene)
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

Loads a glTF asset asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> GLTF
```

Loads a glTF asset asynchronously.

```js
const gltf = await loader.loadAsync( 'models/duck.gltf' );
scene.add( gltf.scene );
```

```swift
let gltf = try await loader.loadAsync("models/duck.gltf")
scene.add(gltf.scene)
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> GLTF
```

Loads a glTF asset asynchronously while reporting progress.

```js
const gltf = await loader.loadAsync( 'models/duck.gltf', onProgress );
```

```swift
let gltf = try await loader.loadAsync("models/duck.gltf", onProgress: { progress in
    print(progress.loaded, progress.total)
})
```

### parse

```swift title="Declaration"
public func parse(
    _ data: Data,
    _ path: String = "",
    onLoad: @escaping (GLTF) -> Void,
    onError: @escaping (Error) -> Void,
)
```

Parses glTF or GLB data and delivers the result through callbacks.

```js
loader.parse( arrayBuffer, 'models/', ( gltf ) => scene.add( gltf.scene ), onError );
```

```swift
loader.parse(data, "models/", onLoad: { gltf in
    scene.add(gltf.scene)
}, onError: { error in
    print(error.localizedDescription)
})
```

### parse (2)

```swift title="Declaration"
public func parse(
    _ data: Data,
    path: String,
    onLoad: @escaping (GLTF) -> Void,
    onError: @escaping (Error) -> Void,
)
```

Parses glTF or GLB data and delivers the result through callbacks.

```js
loader.parse( arrayBuffer, 'models/', ( gltf ) => scene.add( gltf.scene ), onError );
```

```swift
loader.parse(data, path: "models/", onLoad: { gltf in
    scene.add(gltf.scene)
}, onError: { error in
    print(error.localizedDescription)
})
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ data: Data, _ path: String = "") async throws -> GLTF
```

Parses glTF or GLB data asynchronously.

```js
const gltf = await loader.parseAsync( arrayBuffer, 'models/' );
```

```swift
let gltf = try await loader.parseAsync(data, "models/")
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(_ data: Data, path: String) async throws -> GLTF
```

Parses glTF or GLB data asynchronously.

```js
const gltf = await loader.parseAsync( arrayBuffer, 'models/' );
```

```swift
let gltf = try await loader.parseAsync(data, path: "models/")
```

Defined in `Sources/ThreeLoaders/Models/GLTFLoader.swift` and module `ThreeLoaders`.

