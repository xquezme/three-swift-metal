---
title: "AMFLoader"
sidebar_label: "AMFLoader"
description: "Loads AMF (Additive Manufacturing File) models from XML or ZIP-compressed XML."
---

```swift title="Declaration"
open class AMFLoader: Loader
```

Loads AMF (Additive Manufacturing File) models from XML or ZIP-compressed XML.

Materials, colors, alpha transparency, object names, meshes with multiple
volumes, and unit scaling (`millimeter`, `inch`, `feet`, `meter`, `micron`)
are supported. Constellation layout is not supported, matching Three.js.

```js
const loader = new AMFLoader();

const object = await loader.loadAsync( './models/amf/rook.amf' );
scene.add( object );
```

```swift
let loader = AMFLoader()
let object = try await loader.loadAsync("models/amf/rook.amf") as? Group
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

Starts loading an AMF file from the given URL.

```js
loader.load( 'model.amf', ( object ) => scene.add( object ) );
```

```swift
loader.load("model.amf") { object in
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

Loads an AMF file asynchronously.

```js
const object = await loader.loadAsync( 'model.amf' );
```

```swift
let object = try await loader.loadAsync("model.amf") as? Group
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> Group
```

Parses AMF XML or ZIP-compressed AMF bytes and returns the resulting group.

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

Parses AMF data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/AMFLoader.swift` and module `ThreeLoaders`.

