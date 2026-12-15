---
title: "ObjectLoader"
sidebar_label: "ObjectLoader"
description: "Loads objects and scenes from the JSON Object/Scene format."
---

```swift title="Declaration"
open class ObjectLoader: Loader
```

Loads objects and scenes from the JSON Object/Scene format.

The loader reconstructs scenes, meshes, lines, points, cameras, lights,
materials, geometries, textures, skeletons, and animations. Files are loaded
through `FileLoader`.

```js
const loader = new THREE.ObjectLoader();
const object = await loader.loadAsync( 'models/json/example.json' );
scene.add( object );

const parsed = loader.parse( jsonObject );
scene.add( parsed );
```

```swift
let loader = ObjectLoader()
let object = try await loader.loadAsync("models/json/example.json") as? Object3D
scene.add(object ?? Object3D())

let parsed = loader.parse(jsonObject)
scene.add(parsed)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### registerGeometry

```swift title="Declaration"
public static func registerGeometry(
    _ type: String,
    _ factory: @escaping ([String: Any]) -> BufferGeometry,
)
```

Registers a custom geometry factory for deserialization.

```js
THREE.ObjectLoader.registerGeometry( 'MyGeometry', MyGeometry );
```

```swift
ObjectLoader.registerGeometry("MyGeometry") { json in
    BoxGeometry(json["size"] as? CGFloat ?? 1)
}
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Object3D) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading an object or scene from the given URL.

```js
loader.load( 'models/json/example.json', ( object ) => scene.add( object ) );
```

```swift
loader.load("models/json/example.json") { object in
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

Loads an object or scene asynchronously.

```js
const object = await loader.loadAsync( 'models/json/example.json' );
```

```swift
let object = try await loader.loadAsync("models/json/example.json") as? Object3D
```

### parse

```swift title="Declaration"
public func parse(
    _ json: [String: Any],
    _ onLoad: ((Object3D) -> Void)? = nil,
) -> Object3D
```

Parses a serialized object and returns the reconstructed `Object3D`.

When images must be loaded from URLs, `onLoad` is invoked after they finish
loading; otherwise it is invoked synchronously.

```js
const object = loader.parse( json, ( loaded ) => scene.add( loaded ) );
```

```swift
let object = loader.parse(json) { loaded in
    scene.add(loaded)
}
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ json: [String: Any]) async throws -> Object3D
```

Parses a serialized object asynchronously, waiting for referenced images.

```js
const object = await loader.parseAsync( json );
```

```swift
let object = try await loader.parseAsync(json)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses a serialized object through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Materials/ObjectLoader.swift` and module `ThreeLoaders`.

