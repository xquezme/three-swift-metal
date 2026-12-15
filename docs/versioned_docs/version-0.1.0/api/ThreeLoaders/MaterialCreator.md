---
title: "MaterialCreator"
sidebar_label: "MaterialCreator"
description: "Creates MeshPhongMaterial instances from parsed MTL material descriptions."
---

```swift title="Declaration"
open class MaterialCreator
```

Creates `MeshPhongMaterial` instances from parsed MTL material descriptions.

The creator is produced by `MTLLoader.parse(_:_:)` and is also usable
directly with `setMaterials(_:)`. Texture maps are loaded through
`loadTexture(_:mapping:onLoad:onProgress:onError:)`, which consults the
loading manager's registered handlers before falling back to `TextureLoader`.

```js
const material = materials.create( 'material_0' );
```

```swift
let material = materials.create("material_0")
```

## Nested Types

### TextureParams

```swift title="Declaration"
public struct TextureParams: Sendable
```

Resolved texture path plus texture transform parameters.

#### Initializers

##### init

```swift title="Declaration"
public init(url: String = "", scale: Vector2 = Vector2(1, 1), offset: Vector2 = Vector2(0, 0))
```

#### Properties

##### url

```swift title="Declaration"
public var url: String
```

The texture path after option parsing.

##### scale

```swift title="Declaration"
public var scale: Vector2
```

The texture repeat scale.

##### offset

```swift title="Declaration"
public var offset: Vector2
```

The texture offset.

## Initializers

### init

```swift title="Declaration"
public init(baseUrl: String = "", options: MTLLoader.MaterialOptions = MTLLoader.MaterialOptions())
```

## Properties

### baseUrl

```swift title="Declaration"
public var baseUrl: String
```

The base URL prepended to relative texture paths.

### options

```swift title="Declaration"
public var options: MTLLoader.MaterialOptions
```

The options applied when converting and creating materials.

### materialsInfo

```swift title="Declaration"
public var materialsInfo: [String: [String: Any]] = [:]
```

Parsed material descriptions keyed by material name.

### materials

```swift title="Declaration"
public var materials: [String: Material] = [:]
```

Created materials keyed by material name.

### materialsArray

```swift title="Declaration"
public var materialsArray: [Material] = []
```

Created materials in insertion order.

### nameLookup

```swift title="Declaration"
public var nameLookup: [String: Int] = [:]
```

Maps material names to their indices in `materialsArray`.

### crossOrigin

```swift title="Declaration"
public var crossOrigin: String = "anonymous"
```

The cross-origin setting applied to texture loaders.

### priority

```swift title="Declaration"
public var priority: String = "auto"
```

The priority hint applied to newly created texture loaders.

### cache

```swift title="Declaration"
public var cache: String = "default"
```

The cache mode applied to newly created texture loaders.

### side

```swift title="Declaration"
public var side: Side
```

The default side applied to created materials.

### wrap

```swift title="Declaration"
public var wrap: TextureWrapping
```

The default wrapping mode applied to created textures.

### manager

```swift title="Declaration"
public var manager: LoadingManager?
```

The loading manager used to resolve texture handlers.

## Methods

### setCrossOrigin

```swift title="Declaration"
public func setCrossOrigin(_ value: String) -> Self
```

Sets the cross-origin setting used for textures.

### setManager

```swift title="Declaration"
public func setManager(_ value: LoadingManager?)
```

Sets the loading manager used to resolve texture handlers.

### setMaterials

```swift title="Declaration"
public func setMaterials(_ materialsInfo: [String: [String: Any]])
```

Replaces the parsed material descriptions and clears caches.

### convert

```swift title="Declaration"
public func convert(_ materialsInfo: [String: [String: Any]]) -> [String: [String: Any]]
```

Normalizes material property keys and applies color options.

```js
const converted = creator.convert( materialsInfo );
```

```swift
let converted = creator.convert(materialsInfo)
```

### preload

```swift title="Declaration"
public func preload()
```

Creates all materials ahead of first use.

```js
creator.preload();
```

```swift
creator.preload()
```

### getIndex

```swift title="Declaration"
public func getIndex(_ materialName: String) -> Int?
```

Returns the index of a material in `materialsArray`.

```js
const index = creator.getIndex( 'material_0' );
```

```swift
let index = creator.getIndex("material_0")
```

### getAsArray

```swift title="Declaration"
public func getAsArray() -> [Material]
```

Creates and returns every material in order.

```js
const array = creator.getAsArray();
```

```swift
let array = creator.getAsArray()
```

### create

```swift title="Declaration"
open func create(_ materialName: String) -> Material
```

Returns the material with the given name, creating it if needed.

```js
const material = creator.create( 'material_0' );
```

```swift
let material = creator.create("material_0")
```

### createMaterial

```swift title="Declaration"
open func createMaterial(_ materialName: String) -> Material
```

Builds a `MeshPhongMaterial` from the parsed description without caching it.

### getTextureParams

```swift title="Declaration"
public func getTextureParams(
    _ value: String,
    _ materialParameters: inout MeshPhongMaterial.Parameters
) -> TextureParams
```

Parses texture transform and bump/displacement options from a map value.

```js
const params = creator.getTextureParams( '-s 2 2 1 -o 0.5 0.5 0 map.png', materialParams );
```

```swift
var materialParams = MeshPhongMaterial.Parameters()
let params = creator.getTextureParams("-s 2 2 1 -o 0.5 0.5 0 map.png", &materialParams)
```

### loadTexture

```swift title="Declaration"
open func loadTexture(
    _ url: String,
    mapping: TextureMapping? = nil,
    onLoad: ((Texture) -> Void)? = nil,
    onProgress: ((Loader.Progress) -> Void)? = nil,
    onError: ((Error) -> Void)? = nil
) -> Texture
```

Loads a texture through the loading manager's handler or a `TextureLoader`.

```js
const texture = creator.loadTexture( 'textures/diffuse.png' );
```

```swift
let texture = creator.loadTexture("textures/diffuse.png")
```

Defined in `Sources/ThreeLoaders/MTLLoader.swift` and module `ThreeLoaders`.

