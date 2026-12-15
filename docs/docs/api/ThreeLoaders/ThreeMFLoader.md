---
title: "ThreeMFLoader"
sidebar_label: "ThreeMFLoader"
description: "Loads 3D Manufacturing Format (.3mf) archives into a Group."
---

```swift title="Declaration"
open class ThreeMFLoader: Loader
```

Loads 3D Manufacturing Format (`.3mf`) archives into a `Group`.

The loader reads the ZIP container, relationship files, and model XML. It
supports mesh and component objects, build items and transforms, base
materials (including metallic display properties), color groups with vertex
colors, and texture 2D groups. Beam lattices, implicit functions, and
extensions are not supported.

```js
const loader = new ThreeMFLoader();

const object = await loader.loadAsync( './models/3mf/truck.3mf' );
object.rotation.set( - Math.PI / 2, 0, 0 ); // z-up conversion
scene.add( object );
```

```swift
let loader = ThreeMFLoader()
let object = try await loader.loadAsync("models/3mf/truck.3mf") as? Group
object?.rotation.set(-CGFloat.pi / 2, 0, 0) // z-up conversion
scene.add(object ?? Group())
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
    _ onLoad: ((Group) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a 3MF file from the given URL.

```js
loader.load( 'model.3mf', ( object ) => scene.add( object ) );
```

```swift
loader.load("model.3mf") { object in
    scene.add(object)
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

Loads a 3MF file asynchronously.

```js
const object = await loader.loadAsync( 'model.3mf' );
```

```swift
let object = try await loader.loadAsync("model.3mf") as? Group
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> Group
```

Parses 3MF archive bytes and returns the resulting group.

```js
const object = loader.parse( arrayBuffer );
```

```swift
let object = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses 3MF data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/ThreeMFLoader.swift` and module `ThreeLoaders`.

