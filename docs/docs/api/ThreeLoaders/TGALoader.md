---
title: "TGALoader"
sidebar_label: "TGALoader"
description: "Loads TGA textures into RGBA8 DataTexture data."
---

```swift title="Declaration"
open class TGALoader: DataTextureLoader
```

Loads TGA textures into RGBA8 `DataTexture` data.

Supports uncompressed and run-length encoded true-color, grayscale, and
colormapped images for 8-, 16-, 24-, and 32-bit pixels, including all four
origin orientations. The resulting pixels are always RGBA8 in the texture's
top-left orientation, with `flipY = true` and mipmap generation enabled to
match Three.js.

```js
const loader = new TGALoader();
const texture = await loader.loadAsync( 'textures/crate_color8.tga' );
texture.colorSpace = THREE.SRGBColorSpace; // only for color textures
```

```swift
let loader = TGALoader()
let texture = try await loader.loadAsync("textures/crate_color8.tga") as? DataTexture
texture?.colorSpace = SRGBColorSpace // only for color textures
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### parse

```swift title="Declaration"
public override func parse(_ buffer: Data) throws -> TexData
```

Parses TGA bytes and returns texture data.

```js
const texData = loader.parse( arrayBuffer );
```

```swift
let texData = try loader.parse(data)
```

Defined in `Sources/ThreeLoaders/Textures/TGALoader.swift` and module `ThreeLoaders`.

