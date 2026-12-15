---
title: "DRACOLoader"
sidebar_label: "DRACOLoader"
description: "A loader for Draco-compressed geometry."
---

```swift title="Declaration"
open class DRACOLoader: Loader
```

A loader for Draco-compressed geometry.

The configuration surface matches the Three.js loader, but Draco decoding
requires a decoder that is not part of the current codec module. Parsing
and loading report `DRACOLoaderError.decoderUnavailable` through throwing
APIs and `onError` callbacks.

```js
const loader = new DRACOLoader();
loader.setDecoderPath( '/examples/jsm/libs/draco/' );
const geometry = await loader.loadAsync( 'models/draco/bunny.drc' );
```

```swift
let loader = DRACOLoader()
loader.setDecoderPath("/examples/jsm/libs/draco/")
let geometry = try await loader.loadAsync("models/draco/bunny.drc")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### decoderPath

```swift title="Declaration"
public var decoderPath: String = ""
```

The base path used for decoder resources.

### decoderConfig

```swift title="Declaration"
public var decoderConfig: [String: Any] = [:]
```

Decoder configuration options.

### workerLimit

```swift title="Declaration"
public var workerLimit: Int = 4
```

The maximum number of decoding workers.

## Methods

### setDecoderPath

```swift title="Declaration"
public func setDecoderPath(_ path: String) -> Self
```

Sets the base path used for decoder resources.

```js
loader.setDecoderPath( '/examples/jsm/libs/draco/' );
```

```swift
loader.setDecoderPath("/examples/jsm/libs/draco/")
```

### setDecoderConfig

```swift title="Declaration"
public func setDecoderConfig(_ config: [String: Any]) -> Self
```

Sets decoder configuration options.

```js
loader.setDecoderConfig( { type: 'js' } );
```

```swift
loader.setDecoderConfig(["type": "js"])
```

### setWorkerLimit

```swift title="Declaration"
public func setWorkerLimit(_ limit: Int) -> Self
```

Sets the maximum number of decoding workers.

```js
loader.setWorkerLimit( 2 );
```

```swift
loader.setWorkerLimit(2)
```

### preload

```swift title="Declaration"
public func preload()
```

Preloads decoder resources.

```js
loader.preload();
```

```swift
loader.preload()
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((BufferGeometry) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

Starts loading a Draco file from the given URL.

```js
loader.load( 'model.drc', ( geometry ) => scene.add( new THREE.Mesh( geometry ) ) );
```

```swift
loader.load("model.drc") { geometry in
    scene.add(Mesh(geometry))
}
```

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil
) async throws -> Any
```

Loads a Draco file asynchronously through the untyped loader interface.

### loadAsync (2)

```swift title="Declaration"
public func loadAsync(_ url: String) async throws -> BufferGeometry
```

Loads a Draco file asynchronously.

```js
const geometry = await loader.loadAsync( 'model.drc' );
```

```swift
let geometry = try await loader.loadAsync("model.drc")
```

### loadAsync (3)

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((Loader.Progress) -> Void)?
) async throws -> BufferGeometry
```

Loads a Draco file asynchronously while reporting progress.

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) throws -> BufferGeometry
```

Parses Draco bytes and returns the decoded geometry.

```js
const geometry = loader.parse( buffer );
```

```swift
let geometry = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
public func parse(
    _ buffer: Data,
    onLoad: ((BufferGeometry) -> Void)?,
    onError: ((Error) -> Void)?
)
```

Parses Draco bytes and reports the result through callbacks.

```js
loader.parse( buffer, ( geometry ) => scene.add( new THREE.Mesh( geometry ) ), onError );
```

```swift
loader.parse(data, onLoad: { geometry in
    scene.add(Mesh(geometry))
}, onError: { error in
    print(error.localizedDescription)
})
```

### decodeDracoFile

```swift title="Declaration"
public func decodeDracoFile(_ buffer: Data) throws -> BufferGeometry
```

Decodes a Draco buffer into a geometry.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses Draco data through the untyped `Loader` entry point.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases decoder resources.

```js
loader.dispose();
```

```swift
loader.dispose()
```

Defined in `Sources/ThreeLoaders/DRACOLoader.swift` and module `ThreeLoaders`.

