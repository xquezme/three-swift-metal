---
title: "GCodeLoader"
sidebar_label: "GCodeLoader"
description: "Loads G-code toolpaths into a Group of line segments."
---

```swift title="Declaration"
open class GCodeLoader: Loader
```

Loads G-code toolpaths into a `Group` of line segments.

Linear `G0`/`G1` moves are collected into layers by Z height. Extruding
segments use the `"extruded"` green material and travel moves use the
`"path"` red material. Absolute/relative positioning (`G90`/`G91`) and
extrusion overrides (`M82`/`M83`) are supported; arcs are skipped. The
returned group is named `"gcode"` and rotated by `-π/2` around X.

```js
const loader = new GCodeLoader();
const object = await loader.loadAsync( 'models/gcode/benchy.gcode' );
scene.add( object );
```

```swift
let loader = GCodeLoader()
let object = try await loader.loadAsync("models/gcode/benchy.gcode") as? Group
scene.add(object ?? Group())
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### splitLayer

```swift title="Declaration"
public var splitLayer: Bool = false
```

Whether each layer is emitted as its own line pair instead of one merged pair.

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

Starts loading a G-code file from the given URL.

```js
loader.load( 'toolpath.gcode', ( object ) => scene.add( object ) );
```

```swift
loader.load("toolpath.gcode") { object in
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

Loads a G-code file asynchronously.

```js
const object = await loader.loadAsync( 'toolpath.gcode' );
```

```swift
let object = try await loader.loadAsync("toolpath.gcode") as? Group
```

### parse

```swift title="Declaration"
public func parse(_ text: String) throws -> Group
```

Parses G-code text and returns a group of line segments.

```js
const object = loader.parse( text );
```

```swift
let object = try loader.parse(text)
```

### parse (2)

```swift title="Declaration"
public func parse(_ data: Data) throws -> Group
```

Parses G-code bytes and returns a group of line segments.

### parse (3)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses G-code data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/GCodeLoader.swift` and module `ThreeLoaders`.

