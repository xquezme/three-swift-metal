---
title: "HDRLoader"
sidebar_label: "HDRLoader"
description: "Loads Radiance RGBE .hdr textures."
---

```swift title="Declaration"
open class HDRLoader: DataTextureLoader
```

Loads Radiance RGBE `.hdr` textures.

The decoder parses the Radiance header, expands RLE or flat scanlines, and
converts RGBE bytes to linear half-float (`HalfFloatType`, the default) or
full float (`FloatType`) RGBA data. The resulting `DataTexture` uses
linear-sRGB color space, linear filtering, and `flipY = true` to match
Three.js.

```js
const loader = new HDRLoader();
const envMap = await loader.loadAsync( 'textures/equirectangular/blouberg_sunrise_2_1k.hdr' );
envMap.mapping = THREE.EquirectangularReflectionMapping;

scene.environment = envMap;
```

```swift
let loader = HDRLoader()
let envMap = try await loader.loadAsync("textures/equirectangular/blouberg_sunrise_2_1k.hdr") as? DataTexture
envMap?.mapping = EquirectangularReflectionMapping

scene.environment = envMap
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

### parse

```swift title="Declaration"
public override func parse(_ buffer: Data) throws -> TexData
```

Parses Radiance RGBE texture bytes and returns texture data.

```js
const texData = loader.parse( arrayBuffer );
```

```swift
let texData = try loader.parse(data)
```

Defined in `Sources/ThreeLoaders/Textures/HDRLoader.swift` and module `ThreeLoaders`.

