---
title: "OBJLoader"
sidebar_label: "OBJLoader"
description: "Loads Wavefront OBJ geometry into a Group of meshes, lines, and points."
---

```swift title="Declaration"
open class OBJLoader: Loader
```

Loads Wavefront OBJ geometry into a `Group` of meshes, lines, and points.

Each object or group becomes a `Mesh`, `LineSegments`, or `Points` with
`position`, optional `normal`, `uv`, and `color` attributes. Faces are
triangulated as fans, negative indices resolve from the end of the vertex,
normal, or texture coordinate lists, and material declarations add geometry
groups mapped to the materials from an attached `MaterialCreator`. Smoothing
group declarations only toggle `flatShading` on default materials, matching
Three.js.

```js
const loader = new OBJLoader();
const object = await loader.loadAsync( 'models/monster.obj' );
scene.add( object );
```

```swift
let loader = OBJLoader()
let object = try await loader.loadAsync("models/monster.obj") as? Group
scene.add(object ?? Group())
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### materials

```swift title="Declaration"
public var materials: MaterialCreator?
```

The material creator used to create materials for parsed objects.

## Methods

### setMaterials

```swift title="Declaration"
public func setMaterials(_ materials: MaterialCreator?) -> Self
```

Sets the material creator used when constructing parsed objects.

```js
loader.setMaterials( materials );
```

```swift
loader.setMaterials(materials)
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Group) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading an OBJ file from the given URL.

```js
loader.load( 'model.obj', ( object ) => console.log( object ) );
```

```swift
loader.load("model.obj") { object in
    print(object.children.count)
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

Loads an OBJ file asynchronously.

```js
const object = await loader.loadAsync( 'model.obj' );
```

```swift
let object = try await loader.loadAsync("model.obj") as? Group
```

### parse

```swift title="Declaration"
public func parse(_ text: String) -> Group
```

Parses OBJ text and returns a group containing the parsed primitives.

```js
const object = loader.parse( text );
```

```swift
let object = loader.parse(text)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses OBJ data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/OBJLoader.swift` and module `ThreeLoaders`.

