---
title: "GLTFExporter"
sidebar_label: "GLTFExporter"
description: "An exporter for glTF 2.0."
---

```swift title="Declaration"
public final class GLTFExporter
```

An exporter for glTF 2.0.

The exporter writes glTF JSON with an embedded base64 buffer or a binary GLB
container for scenes and object hierarchies, including meshes, lines, points,
materials, textures, skins, morph targets, cameras, punctual lights, and
animation clips. Materials support `KHR_materials_unlit`,
`KHR_materials_emissive_strength`, `KHR_materials_clearcoat`, and
`KHR_materials_transmission`; textures embed PNG, JPEG, or WebP images
through ImageIO when the format is available.

```js
const exporter = new GLTFExporter();
const data = await exporter.parseAsync( scene, options );
```

```swift
let exporter = GLTFExporter()
let data = try await exporter.parseAsync(scene, GLTFExporter.Options(binary: true))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

Export options of `GLTFExporter`.

```js
const options = { binary: true, onlyVisible: false };
```

```swift
var options = GLTFExporter.Options(binary: true)
options.onlyVisible = false
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    trs: Bool = false,
    onlyVisible: Bool = true,
    binary: Bool = false,
    maxTextureSize: Float = .infinity,
    animations: [AnimationClip] = [],
    includeCustomExtensions: Bool = false,
    copyright: String? = nil
)
```

Creates export options for `GLTFExporter`.

#### Properties

##### trs

```swift title="Declaration"
public var trs: Bool
```

Export position, rotation, and scale instead of a matrix per node.

##### onlyVisible

```swift title="Declaration"
public var onlyVisible: Bool
```

Export only visible 3D objects.

##### binary

```swift title="Declaration"
public var binary: Bool
```

Export in binary (.glb) format instead of JSON (.gltf).

##### maxTextureSize

```swift title="Declaration"
public var maxTextureSize: Float
```

Restricts image width and height to this value.

##### animations

```swift title="Declaration"
public var animations: [AnimationClip]
```

Animation clips included in the export.

##### includeCustomExtensions

```swift title="Declaration"
public var includeCustomExtensions: Bool
```

Export custom glTF extensions defined on `userData["gltfExtensions"]`.

##### copyright

```swift title="Declaration"
public var copyright: String?
```

Optional copyright notice embedded in the asset metadata.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new glTF exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(
    input: Any,
    options: Options = Options(),
    onDone: @escaping (Any) -> Void,
    onError: ((Error) -> Void)? = nil
)
```

Parses the given scenes and generates the glTF output.

When `options.binary` is `false` the callback receives the glTF JSON
dictionary with a base64-embedded buffer URI. When it is `true` the callback
receives GLB `Data`.

```js
const exporter = new GLTFExporter();
exporter.parse( scene, ( result ) => console.log( result ), console.error, options );
```

```swift
let exporter = GLTFExporter()
exporter.parse(
    input: scene,
    options: GLTFExporter.Options(binary: true),
    onDone: { result in print(result) },
    onError: { error in print(error) }
)
```

### parse (2)

```swift title="Declaration"
public func parse(
    _ input: Any,
    _ onDone: @escaping (Any) -> Void,
    _ onError: @escaping (Error) -> Void,
    _ options: Options = Options()
)
```

Parses the given scenes and generates the glTF output.

```js
const exporter = new GLTFExporter();
exporter.parse( scene, onDone, onError, options );
```

```swift
let exporter = GLTFExporter()
exporter.parse(scene, { result in print(result) }, { error in print(error) })
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ input: Any, _ options: Options = Options()) async throws -> Any
```

Asynchronously parses the given scenes and returns the glTF output.

Resolves to a glTF JSON dictionary when `options.binary` is `false`, or to
GLB `Data` when it is `true`.

```js
const exporter = new GLTFExporter();
const data = await exporter.parseAsync( scene, { binary: true } );
```

```swift
let exporter = GLTFExporter()
let data = try await exporter.parseAsync(scene, GLTFExporter.Options(binary: true))
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(input: Any, options: Options = Options()) async throws -> Any
```

Asynchronously parses the given scenes and returns the glTF output.

```js
const exporter = new GLTFExporter();
const data = await exporter.parseAsync( scene, { binary: true } );
```

```swift
let exporter = GLTFExporter()
let data = try await exporter.parseAsync(input: scene, options: GLTFExporter.Options(binary: true))
```

Defined in `Sources/ThreeExporters/GLTFExporter.swift` and module `ThreeExporters`.

