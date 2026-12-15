---
title: "EXRLoader"
sidebar_label: "EXRLoader"
description: "Loads OpenEXR .exr textures into half-float or float DataTexture data."
---

```swift title="Declaration"
open class EXRLoader: DataTextureLoader
```

Loads OpenEXR `.exr` textures into half-float or float `DataTexture` data.

The decoder parses the OpenEXR header and channel list, reads scanline
offsets, and expands uncompressed, RLE, ZIPS, and ZIP scanline blocks.
RGB, luminance/chroma (`Y`, `RY`, `BY`), and single-channel `Y` images are
supported, with output formats `RGBAFormat`, `RGFormat`, and `RedFormat`.

```js
const loader = new EXRLoader();
const texture = await loader.loadAsync( 'textures/memorial.exr' );
texture.mapping = THREE.EquirectangularReflectionMapping;
```

```swift
let loader = EXRLoader()
let texture = try await loader.loadAsync("textures/memorial.exr") as? DataTexture
texture?.mapping = EquirectangularReflectionMapping
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### type

```swift title="Declaration"
public var type: TextureDataType = HalfFloatType
```

The requested texture data type: `HalfFloatType` by default, or `FloatType`.

### outputFormat

```swift title="Declaration"
public var outputFormat: TextureFormat = RGBAFormat
```

The output texture format: `RGBAFormat` by default, `RGFormat`, or `RedFormat`.

### part

```swift title="Declaration"
public var part: Int = 0
```

For multi-part EXR files, the index of the part to load.

## Methods

### setDataType

```swift title="Declaration"
public func setDataType(_ value: TextureDataType) -> Self
```

Sets the texture data type used by `parse(_:)`.

```js
loader.setDataType( THREE.FloatType );
```

```swift
loader.setDataType(FloatType)
```

### setOutputFormat

```swift title="Declaration"
public func setOutputFormat(_ value: TextureFormat) -> Self
```

Sets the texture output format used by `parse(_:)`.

```js
loader.setOutputFormat( THREE.RGFormat );
```

```swift
loader.setOutputFormat(RGFormat)
```

### setPart

```swift title="Declaration"
public func setPart(_ value: Int) -> Self
```

Selects the part index used when parsing a multi-part EXR file.

```js
loader.setPart( 1 );
```

```swift
loader.setPart(1)
```

### parse

```swift title="Declaration"
public override func parse(_ buffer: Data) throws -> TexData
```

Parses OpenEXR bytes and returns texture data.

```js
const texData = loader.parse( arrayBuffer );
```

```swift
let texData = try loader.parse(data)
```

Defined in `Sources/ThreeLoaders/XR/EXRLoader.swift` and module `ThreeLoaders`.

