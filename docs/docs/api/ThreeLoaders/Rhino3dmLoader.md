---
title: "Rhino3dmLoader"
sidebar_label: "Rhino3dmLoader"
description: "A loader for Rhinoceros 3D files and objects."
---

```swift title="Declaration"
open class Rhino3dmLoader: Loader
```

A loader for Rhinoceros 3D files and objects.

The loader reads OpenNURBS 3DM archives natively. It converts meshes, point
clouds, points, curves, text dots, lights, materials, layers, and instance
definitions into ThreeSwift objects. It does not use JavaScript or
WebAssembly.

The returned root object is rotated from the Z-up 3DM frame to the Y-up
Three.swift frame. The root scale converts the model units to meters. You
can read the unit scale from `userData["settings"]`.

```js
const loader = new Rhino3dmLoader();
loader.setLibraryPath( 'https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/' );

const object = await loader.loadAsync( 'models/3dm/Rhino_Logo.3dm' );
scene.add( object );
```

```swift
let loader = Rhino3dmLoader()
loader.setLibraryPath("https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/")

let object = try await loader.loadAsync("models/3dm/Rhino_Logo.3dm") as? Object3D
if let object {
    scene.add(object)
}
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

### init (2)

```swift title="Declaration"
public convenience init(manager: LoadingManager?)
```

Creates a loader with the given loading manager.

```js
const loader = new Rhino3dmLoader( manager );
```

```swift
let loader = Rhino3dmLoader(manager: manager)
```

## Properties

### libraryPath

```swift title="Declaration"
public var libraryPath: String = ""
```

The path to a folder with library files.

The native reader does not load JavaScript or WebAssembly files. The
loader keeps this value for API compatibility.

### url

```swift title="Declaration"
public var url: String = ""
```

The URL of the last loaded asset.

### workerLimit

```swift title="Declaration"
public var workerLimit: Int = 4
```

The maximum number of workers used to decode objects.

The native reader decodes on the main actor. The loader keeps this
value for API compatibility.

### subdivisionLevel

```swift title="Declaration"
public var subdivisionLevel: Int = 3
```

The number of global subdivisions applied to SubD objects.

The native reader does not convert SubD objects. The loader keeps this
value for API compatibility.

### materials

```swift title="Declaration"
public var materials: [Material] = []
```

The materials created by the loader.

### warnings

```swift title="Declaration"
public var warnings: [[String: Any]] = []
```

The warnings collected while decoding.

Each warning is a dictionary with a `message`, a `type`, and an
optional `guid` value.

## Methods

### setLibraryPath

```swift title="Declaration"
public func setLibraryPath(_ path: String) -> Self
```

Sets the path to a folder with library files.

```js
loader.setLibraryPath( 'https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/' );
```

```swift
loader.setLibraryPath("https://cdn.jsdelivr.net/npm/rhino3dm@8.32.1/")
```

### setWorkerLimit

```swift title="Declaration"
public func setWorkerLimit(_ workerLimit: Int) -> Self
```

Sets the maximum number of workers used to decode objects.

```js
loader.setWorkerLimit( 2 );
```

```swift
loader.setWorkerLimit(2)
```

### setSubdivisionLevel

```swift title="Declaration"
public func setSubdivisionLevel(_ level: Int) -> Self
```

Sets the number of global subdivisions applied to SubD objects.

```js
loader.setSubdivisionLevel( 2 );
```

```swift
loader.setSubdivisionLevel(2)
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

Starts loading a 3DM file from the given URL.

```js
loader.load( 'models/3dm/Rhino_Logo.3dm', ( object ) => scene.add( object ) );
```

```swift
loader.load("models/3dm/Rhino_Logo.3dm") { object in
    scene.add(object)
}
```

### load (2)

```swift title="Declaration"
public func load(
    _ url: String,
    onLoad: ((Object3D) -> Void)?,
    onProgress: ((Loader.Progress) -> Void)? = nil,
    onError: ((Error) -> Void)? = nil,
)
```

Starts loading a 3DM file from the given URL with labeled callbacks.

### load (3)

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

Loads a 3DM file asynchronously.

```js
const object = await loader.loadAsync( 'models/3dm/Rhino_Logo.3dm' );
```

```swift
let object = try await loader.loadAsync("models/3dm/Rhino_Logo.3dm") as? Object3D
```

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> Object3D
```

Loads a 3DM file asynchronously and returns the root object.

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?,
) async throws -> Object3D
```

Loads a 3DM file asynchronously and reports progress.

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> Object3D
```

Parses 3DM data and returns the root object.

```js
const object = loader.parse( arrayBuffer );
```

```swift
let object = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
public func parse(
    _ data: Data,
    onLoad: @escaping (Object3D) -> Void,
    onError: @escaping (Error) -> Void,
)
```

Parses 3DM data and delivers the result through callbacks.

```js
loader.parse( arrayBuffer, onLoad, onError );
```

```swift
loader.parse(data, onLoad: { object in
    scene.add(object)
}, onError: { error in
    print(error.localizedDescription)
})
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ data: Data) async throws -> Object3D
```

Parses 3DM data asynchronously and returns the root object.

```js
const object = await loader.parseAsync( arrayBuffer );
```

```swift
let object = try await loader.parseAsync(data)
```

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

### decodeObjects

```swift title="Declaration"
public func decodeObjects(_ buffer: Data, _ url: String) async throws -> Object3D
```

Decodes 3DM data and returns the root object.

```js
const object = await loader.decodeObjects( buffer, 'models/3dm/Rhino_Logo.3dm' );
```

```swift
let object = try await loader.decodeObjects(data, "models/3dm/Rhino_Logo.3dm")
```

### debug

```swift title="Declaration"
public func debug()
```

Prints debug information about the loader.

### dispose

```swift title="Declaration"
public func dispose()
```

Frees the cached materials and warnings.

Defined in `Sources/ThreeLoaders/Models/Rhino3dmLoader.swift` and module `ThreeLoaders`.

