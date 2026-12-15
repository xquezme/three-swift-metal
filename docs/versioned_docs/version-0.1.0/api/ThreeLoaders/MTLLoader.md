---
title: "MTLLoader"
sidebar_label: "MTLLoader"
description: "Loads materials from the Material Template Library (.mtl) format."
---

```swift title="Declaration"
open class MTLLoader: Loader
```

Loads materials from the Material Template Library (`.mtl`) format.

`MTLLoader.parse(_:_:)` produces a `MaterialCreator` that maps MTL material
descriptions to `MeshPhongMaterial` instances, including diffuse, specular,
and emissive colors, opacity, shininess, and texture maps with their
`-bm`, `-mm`, `-s`, and `-o` parameters. Texture paths resolve against
`resourcePath` when set, otherwise against the path passed to `parse`.

```js
const loader = new MTLLoader();
const materials = await loader.loadAsync( 'models/obj/male02/male02.mtl' );

const objLoader = new OBJLoader();
objLoader.setMaterials( materials );
```

```swift
let loader = MTLLoader()
let materials = try await loader.loadAsync("models/obj/male02/male02.mtl") as? MaterialCreator

let objLoader = OBJLoader()
objLoader.setMaterials(materials)
```

## Nested Types

### MaterialOptions

```swift title="Declaration"
public struct MaterialOptions: Sendable
```

Options controlling how parsed material properties are interpreted.

#### Initializers

##### init

```swift title="Declaration"
public init(
    side: Side = FrontSide,
    wrap: TextureWrapping = RepeatWrapping,
    normalizeRGB: Bool = false,
    ignoreZeroRGBs: Bool = false,
    invertTrProperty: Bool = false
)
```

#### Properties

##### side

```swift title="Declaration"
public var side: Side
```

The side applied to created materials. Defaults to `FrontSide`.

##### wrap

```swift title="Declaration"
public var wrap: TextureWrapping
```

The wrapping mode applied to created textures. Defaults to `RepeatWrapping`.

##### normalizeRGB

```swift title="Declaration"
public var normalizeRGB: Bool
```

Whether `Ka`, `Kd`, and `Ks` values in the `0...255` range are scaled to `0...1`.

##### ignoreZeroRGBs

```swift title="Declaration"
public var ignoreZeroRGBs: Bool
```

Whether all-zero `Ka`, `Kd`, and `Ks` values are discarded.

##### invertTrProperty

```swift title="Declaration"
public var invertTrProperty: Bool
```

Whether `Tr` values are inverted before computing opacity.

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### materialOptions

```swift title="Declaration"
public var materialOptions: MaterialOptions = MaterialOptions()
```

The options used when creating materials from parsed MTL data.

## Methods

### setMaterialOptions

```swift title="Declaration"
public func setMaterialOptions(_ value: MaterialOptions) -> Self
```

Sets the material options used when creating materials.

```js
loader.setMaterialOptions( { side: THREE.DoubleSide, normalizeRGB: true } );
```

```swift
loader.setMaterialOptions(.init(side: DoubleSide, normalizeRGB: true))
```

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((MaterialCreator) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

Starts loading an MTL file from the given URL.

```js
loader.load( 'model.mtl', ( materials ) => console.log( materials ) );
```

```swift
loader.load("model.mtl") { materials in
    print(materials.materialsInfo.keys)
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

Loads an MTL file asynchronously.

```js
const materials = await loader.loadAsync( 'model.mtl' );
```

```swift
let materials = try await loader.loadAsync("model.mtl") as? MaterialCreator
```

### parse

```swift title="Declaration"
public func parse(_ text: String, _ path: String = "") -> MaterialCreator
```

Parses MTL text and returns a material creator.

```js
const materials = loader.parse( mtlText, 'models/' );
```

```swift
let materials = loader.parse(mtlText, "models/")
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses MTL text through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/MTLLoader.swift` and module `ThreeLoaders`.

