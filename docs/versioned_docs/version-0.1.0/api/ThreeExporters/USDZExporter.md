---
title: "USDZExporter"
sidebar_label: "USDZExporter"
description: "An exporter for USDZ."
---

```swift title="Declaration"
public final class USDZExporter
```

An exporter for USDZ.

The exporter serializes a scene or object hierarchy into a USDA layer and
packages it with aligned PNG or JPEG textures in an uncompressed, 64-byte
aligned USDZ archive. Meshes, `UsdPreviewSurface` materials, cameras,
basic light prims, and `position`, `quaternion`, and `scale` animation
samples on transform ops are supported.

```js
const exporter = new USDZExporter();
const arraybuffer = await exporter.parseAsync( scene );
```

```swift
let exporter = USDZExporter()
let data = try await exporter.parseAsync(scene)
```

## Nested Types

### AR

```swift title="Declaration"
public struct AR: Sendable, Equatable
```

Anchoring settings for AR Quick Look.

```js
const ar = {
    anchoring: { type: 'plane' },
    planeAnchoring: { alignment: 'horizontal' },
};
```

```swift
var ar = USDZExporter.AR()
ar.anchoring.type = "plane"
ar.planeAnchoring.alignment = "horizontal"
```

#### Nested Types

##### Anchoring

```swift title="Declaration"
public struct Anchoring: Sendable, Equatable
```

The anchoring type written to `preliminary:anchoring:type`.

###### Initializers

###### init

```swift title="Declaration"
public init(type: String = "plane")
```

Creates anchoring settings.

###### Properties

###### type

```swift title="Declaration"
public var type: String
```

The anchoring type. The default is `"plane"`.

##### PlaneAnchoring

```swift title="Declaration"
public struct PlaneAnchoring: Sendable, Equatable
```

The plane alignment written to `preliminary:planeAnchoring:alignment`.

###### Initializers

###### init

```swift title="Declaration"
public init(alignment: String = "horizontal")
```

Creates plane anchoring settings.

###### Properties

###### alignment

```swift title="Declaration"
public var alignment: String
```

The plane alignment. The default is `"horizontal"`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    anchoring: Anchoring = Anchoring(),
    planeAnchoring: PlaneAnchoring = PlaneAnchoring()
)
```

Creates AR anchoring options.

#### Properties

##### anchoring

```swift title="Declaration"
public var anchoring: Anchoring
```

The anchoring settings.

##### planeAnchoring

```swift title="Declaration"
public var planeAnchoring: PlaneAnchoring
```

The plane anchoring settings.

### Options

```swift title="Declaration"
public struct Options
```

Export options of `USDZExporter`.

```js
const options = { maxTextureSize: 1024, includeAnchoringProperties: true };
```

```swift
var options = USDZExporter.Options()
options.maxTextureSize = 1024
options.includeAnchoringProperties = true
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    maxTextureSize: Float = 1024,
    includeAnchoringProperties: Bool = true,
    onlyVisible: Bool = true,
    ar: AR = AR(),
    quickLookCompatible: Bool = false,
    animations: [AnimationClip] = [],
    animationFrameRate: Float = 60
)
```

Creates export options for `USDZExporter`.

#### Properties

##### maxTextureSize

```swift title="Declaration"
public var maxTextureSize: Float
```

Maximum texture width and height. The default is `1024`.

##### includeAnchoringProperties

```swift title="Declaration"
public var includeAnchoringProperties: Bool
```

Whether to include AR anchoring properties on the scene node.

##### onlyVisible

```swift title="Declaration"
public var onlyVisible: Bool
```

Export only visible objects.

##### ar

```swift title="Declaration"
public var ar: AR
```

AR anchoring settings used when `includeAnchoringProperties` is `true`.

##### quickLookCompatible

```swift title="Declaration"
public var quickLookCompatible: Bool
```

Whether to adjust texture transforms for Quick Look quirks.

##### animations

```swift title="Declaration"
public var animations: [AnimationClip]
```

Animation clips baked into transform op time samples.

##### animationFrameRate

```swift title="Declaration"
public var animationFrameRate: Float
```

Time codes per second used for animation samples. The default is `60`.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new USDZ exporter.

## Properties

### textureUtils

```swift title="Declaration"
public var textureUtils: (any USDZTextureUtils)?
```

Texture utils used to decompress `CompressedTexture` inputs.

## Methods

### setTextureUtils

```swift title="Declaration"
public func setTextureUtils(_ utils: (any USDZTextureUtils)?)
```

Sets the texture utils used to decompress compressed textures.

```js
exporter.setTextureUtils( textureUtils );
```

```swift
exporter.setTextureUtils(textureUtils)
```

### parse

```swift title="Declaration"
public func parse(
    _ scene: Object3D,
    options: Options = Options(),
    onDone: @escaping (Data) -> Void,
    onError: ((Error) -> Void)? = nil
)
```

Parses the given 3D object and generates the USDZ output.

```js
const exporter = new USDZExporter();
exporter.parse( scene, onDone, onError, options );
```

```swift
let exporter = USDZExporter()
exporter.parse(
    scene,
    options: USDZExporter.Options(),
    onDone: { data in print(data.count) },
    onError: { error in print(error) }
)
```

### parse (2)

```swift title="Declaration"
public func parse(
    _ scene: Object3D,
    _ onDone: @escaping (Data) -> Void,
    _ onError: @escaping (Error) -> Void,
    _ options: Options = Options()
)
```

Parses the given 3D object and generates the USDZ output.

```js
const exporter = new USDZExporter();
exporter.parse( scene, onDone, onError, options );
```

```swift
let exporter = USDZExporter()
exporter.parse(scene, { data in print(data.count) }, { error in print(error) })
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ scene: Object3D, _ options: Options = Options()) async throws -> Data
```

Asynchronously parses the given 3D object and returns the USDZ archive.

```js
const exporter = new USDZExporter();
const arraybuffer = await exporter.parseAsync( scene );
```

```swift
let exporter = USDZExporter()
let data = try await exporter.parseAsync(scene)
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(scene: Object3D, options: Options = Options()) async throws -> Data
```

Asynchronously parses the given 3D object and returns the USDZ archive.

```js
const exporter = new USDZExporter();
const arraybuffer = await exporter.parseAsync( scene, options );
```

```swift
let exporter = USDZExporter()
let data = try await exporter.parseAsync(scene, options: USDZExporter.Options())
```

Defined in `Sources/ThreeExporters/USDZExporter.swift` and module `ThreeExporters`.

