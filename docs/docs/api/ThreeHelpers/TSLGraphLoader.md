---
title: "TSLGraphLoader"
sidebar_label: "TSLGraphLoader"
description: "Loads and parses TSL graph JSON files and stores graph data persistently."
---

```swift title="Declaration"
public final class TSLGraphLoader
```

Loads and parses TSL graph JSON files and stores graph data persistently.

The loader parses the generated linear JavaScript graph format into native node
expressions. It applies assignments to `NodeMaterial` instances.

```js
const loader = new TSLGraphLoader();
loader.load( 'tsl-graphs.json', ( applier ) => applier.apply( scene ) );
```

```swift
let loader = TSLGraphLoader()
loader.load("tsl-graphs.json") { applier in
    applier.apply(scene)
}
```

## Initializers

### init

```swift title="Declaration"
public init(_ manager: LoadingManager? = nil)
```

Creates a graph loader with an optional loading manager.

## Properties

### storage

```swift title="Declaration"
public static var storage: UserDefaults = .standard
```

The user defaults used for persistent graph and code storage.

### manager

```swift title="Declaration"
public var manager: LoadingManager
```

The loading manager used by the loader.

### path

```swift title="Declaration"
public var path: String = ""
```

The base path prepended to loaded URLs.

### requestHeader

```swift title="Declaration"
public var requestHeader: [String: String] = [:]
```

The request headers sent with HTTP requests.

### hasGraphs

```swift title="Declaration"
public static var hasGraphs: Bool
```

Whether any material codes are stored.

```js
const hasGraphs = TSLGraphLoader.hasGraphs;
```

```swift
let hasGraphs = TSLGraphLoader.hasGraphs
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((TSLGraphLoaderApplier) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a graph file and passes the parsed applier to `onLoad`.

```js
loader.load( 'tsl-graphs.json', ( applier ) => applier.apply( scene ) );
```

```swift
loader.load("tsl-graphs.json") { applier in
    applier.apply(scene)
}
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> TSLGraphLoaderApplier
```

Loads a graph file asynchronously and returns the parsed applier.

```js
const applier = await loader.loadAsync( 'tsl-graphs.json' );
applier.apply( scene );
```

```swift
let applier = try await loader.loadAsync("tsl-graphs.json")
applier.apply(scene)
```

### setPath

```swift title="Declaration"
public func setPath(_ path: String) -> Self
```

Sets the base path prepended to loaded URLs.

```js
loader.setPath( 'assets/' );
```

```swift
loader.setPath("assets/")
```

### setRequestHeader

```swift title="Declaration"
public func setRequestHeader(_ headers: [String: String]) -> Self
```

Sets the request headers sent with HTTP requests.

```js
loader.setRequestHeader( { 'X-Token': 'abc' } );
```

```swift
loader.setRequestHeader(["X-Token": "abc"])
```

### abort

```swift title="Declaration"
public func abort() -> Self
```

Cancels an active `load` request.

```js
loader.abort();
```

```swift
loader.abort()
```

### parseMaterial

```swift title="Declaration"
public func parseMaterial(_ json: [String: Any]) throws -> TSLGraphMaterialFunction
```

Parses one material graph entry and returns its apply function.

```js
const tslGraphFns = loader.parseMaterial( json.material );
```

```swift
let function = try loader.parseMaterial(materialJSON)
function(material)
```

### parseMaterials

```swift title="Declaration"
public func parseMaterials(_ json: [String: Any]) throws -> [String: TSLGraphMaterialFunction]
```

Parses a map of material graph entries and returns apply functions keyed by name.

```js
const tslGraphFns = loader.parseMaterials( json.materials );
```

```swift
let functions = try loader.parseMaterials(materialsJSON)
```

### parse

```swift title="Declaration"
public func parse(_ json: [String: Any]) throws -> TSLGraphLoaderApplier
```

Parses a graph JSON document and returns an applier.

The parser accepts a single `material`, a `materials` map, or an import
document with `codes` and `graphs`.

```js
const applier = loader.parse( json );
applier.apply( scene );
```

```swift
let applier = try loader.parse(json)
applier.apply(scene)
```

### getCodes

```swift title="Declaration"
public static func getCodes() -> [String: Any]
```

Returns the stored material codes.

```js
const codes = TSLGraphLoader.getCodes();
```

```swift
let codes = TSLGraphLoader.getCodes()
```

### setCodes

```swift title="Declaration"
public static func setCodes(_ codes: [String: Any])
```

Stores the material codes.

```js
TSLGraphLoader.setCodes( codes );
```

```swift
TSLGraphLoader.setCodes(codes)
```

### setGraph

```swift title="Declaration"
public static func setGraph(_ graphId: String, _ graphData: Any)
```

Stores one graph under `tsl-graph:<id>`.

```js
TSLGraphLoader.setGraph( 'mat_4-basic', graphData );
```

```swift
TSLGraphLoader.setGraph("mat_4-basic", graphData)
```

### getGraph

```swift title="Declaration"
public static func getGraph(_ graphId: String) -> Any?
```

Returns the stored graph for an identifier, or `nil` when absent.

```js
const graph = TSLGraphLoader.getGraph( 'mat_4-basic' );
```

```swift
let graph = TSLGraphLoader.getGraph("mat_4-basic")
```

### deleteGraph

```swift title="Declaration"
public static func deleteGraph(_ graphId: String)
```

Removes one stored graph.

```js
TSLGraphLoader.deleteGraph( 'mat_4-basic' );
```

```swift
TSLGraphLoader.deleteGraph("mat_4-basic")
```

### setGraphs

```swift title="Declaration"
public static func setGraphs(_ json: [String: Any]) throws -> [String: Any]
```

Replaces all stored graphs and codes from an import document.

```js
TSLGraphLoader.setGraphs( json );
```

```swift
try TSLGraphLoader.setGraphs(json)
```

### clearGraphs

```swift title="Declaration"
public static func clearGraphs()
```

Removes all stored graph entries and codes.

```js
TSLGraphLoader.clearGraphs();
```

```swift
TSLGraphLoader.clearGraphs()
```

Defined in `Sources/ThreeHelpers/Utilities/TSLGraphLoader.swift` and module `ThreeHelpers`.

