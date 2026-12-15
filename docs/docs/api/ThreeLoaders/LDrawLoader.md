---
title: "LDrawLoader"
sidebar_label: "LDrawLoader"
description: "Loads LDraw models (.ldr, .dat) into a Group."
---

```swift title="Declaration"
open class LDrawLoader: Loader
```

Loads LDraw models (`.ldr`, `.dat`) into a `Group`.

The loader parses the LDraw line format, embedded `0 FILE` subparts, color
directives (`0 !COLOUR`), BFC winding, building steps, faces, line segments,
and conditional line segments. Primitives are merged into parent geometry;
parts become nested groups with decomposed transforms. External subobject
files are resolved from `partsLibraryPath` through `FileLoader` when
loading asynchronously or from the parts cache.

```js
const loader = new LDrawLoader();
loader.setPartsLibraryPath( './parts/' );
loader.setConditionalLineMaterial( ConditionalLineMaterial );
await loader.preloadMaterials( 'colors.ldconfig' );

const group = await loader.loadAsync( 'models/ldraw/officialLibrary/models/car.ldr' );
scene.add( group );
```

```swift
let loader = LDrawLoader()
loader.setPartsLibraryPath("./parts/")
try await loader.preloadMaterials("colors.ldconfig")

let group = try await loader.loadAsync("models/ldraw/car.ldr") as? Group
scene.add(group ?? Group())
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### MAIN_COLOUR_CODE

```swift title="Declaration"
public static let MAIN_COLOUR_CODE = "16"
public static let MAIN_EDGE_COLOUR_CODE = "24"
public static let COLOUR_CODE_PREFIX = "0x2"
```

### materials

```swift title="Declaration"
public var materials: [Material] = []
```

The materials created from color directives and defaults.

### materialLibrary

```swift title="Declaration"
public var materialLibrary: [String: Material] = [:]
```

Materials keyed by their LDraw color code.

### smoothNormals

```swift title="Declaration"
public var smoothNormals: Bool = true
```

Whether shared vertices should use continuously smoothed normals.

Retained for API compatibility with Three.js; the current mesh builder
emits flat per-face normals.

### partsLibraryPath

```swift title="Declaration"
public var partsLibraryPath: String = ""
/// Optional filename remapping applied before resolving subobjects.
```

Base path used to request external part files.

### fileMap

```swift title="Declaration"
public var fileMap: [String: String] = [:]
```

### missingColorMaterial

```swift title="Declaration"
public var missingColorMaterial: MeshStandardMaterial =
```

Material used for faces with an unknown color code.

### missingEdgeColorMaterial

```swift title="Declaration"
public var missingEdgeColorMaterial: LineBasicMaterial =
```

Edge material used for lines with an unknown color code.

## Methods

### setPartsLibraryPath

```swift title="Declaration"
public func setPartsLibraryPath(_ path: String) -> Self
```

Sets the base path for the parts library and returns the loader.

### setFileMap

```swift title="Declaration"
public func setFileMap(_ map: [String: String]) -> Self
```

Sets a filename remapping table and returns the loader.

### setConditionalLineMaterial

```swift title="Declaration"
public func setConditionalLineMaterial<T: LineBasicMaterial>(_ type: T.Type) -> Self
```

Sets the line material class used for conditional line segments.

### setMaterials

```swift title="Declaration"
public func setMaterials(_ materials: [Material]) -> Self
```

Replaces the material library.

### addMaterials

```swift title="Declaration"
public func addMaterials(_ materials: [Material]) -> Self
```

Appends a list of materials to the library.

### clearMaterials

```swift title="Declaration"
public func clearMaterials() -> Self
```

Clears the material library and edge-material cache.

### addMaterial

```swift title="Declaration"
public func addMaterial(
    _ material: Material,
    _ name: String? = nil,
    _ code: String? = nil,
) -> Self
```

Adds a material to the library, keyed by its color code.

### addDefaultMaterials

```swift title="Declaration"
public func addDefaultMaterials() -> Self
```

Adds the default main and edge materials and the missing-color fallbacks.

### getMaterial

```swift title="Declaration"
public func getMaterial(_ colorCode: String) -> Material?
```

Returns the material for a color code, including direct `0x2` colors.

### preloadMaterials

```swift title="Declaration"
public func preloadMaterials(_ url: String) async throws
```

Loads and parses an LDConfig file, adding declared colors to the library.

```js
await loader.preloadMaterials( 'colors.ldconfig' );
```

```swift
try await loader.preloadMaterials("colors.ldconfig")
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

Starts loading an LDraw file from the given URL.

```js
loader.load( 'car.ldr', ( group ) => scene.add( group ) );
```

```swift
loader.load("car.ldr") { group in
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

Loads an LDraw file asynchronously, fetching external parts as needed.

```js
const group = await loader.loadAsync( 'car.ldr' );
```

```swift
let group = try await loader.loadAsync("car.ldr") as? Group
```

### parse

```swift title="Declaration"
public func parse(_ text: String) throws -> Group
```

Parses LDraw text and returns the resulting group.

```js
const group = loader.parse( ldrawText );
```

```swift
let group = try loader.parse(ldrawText)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses LDraw data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/LDrawLoader.swift` and module `ThreeLoaders`.

