---
title: "TDSLoader"
sidebar_label: "TDSLoader"
description: "Loads 3DS models, materials, textures, and mesh transforms."
---

```swift title="Declaration"
open class TDSLoader: Loader
```

Loads 3DS models, materials, textures, and mesh transforms.

The loader reads the 3DS binary chunk structure (including named objects,
triangle meshes, face material groups, local matrices, material entries,
and texture map chunks). Vertex normals are generated when the file does not
provide them.

```js
const loader = new TDSLoader();
loader.setResourcePath( 'models/3ds/portalgun/textures/' );
const object = await loader.loadAsync( 'models/3ds/portalgun/portalgun.3ds' );
scene.add( object );
```

```swift
let loader = TDSLoader()
loader.setResourcePath("models/3ds/portalgun/textures/")
let object = try await loader.loadAsync("models/3ds/portalgun/portalgun.3ds")
scene.add(object)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### debug

```swift title="Declaration"
public var debug: Bool = false
```

Whether debug parsing messages should be emitted.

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

Starts loading a 3DS file from the given URL.

```js
loader.load( 'model.3ds', ( group ) => scene.add( group ) );
```

```swift
loader.load("model.3ds") { group in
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

Loads a 3DS file asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> Group
```

Loads a 3DS file asynchronously.

```js
const group = await loader.loadAsync( 'model.3ds' );
```

```swift
let group = try await loader.loadAsync("model.3ds")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> Group
```

Loads a 3DS file asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ data: Data, _ path: String = "") throws -> Group
```

Parses 3DS bytes and returns the resulting group.

```js
const group = loader.parse( arrayBuffer, 'models/3ds/' );
```

```swift
let group = try loader.parse(data, "models/3ds/")
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses 3DS data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Data/TDSLoader.swift` and module `ThreeLoaders`.

