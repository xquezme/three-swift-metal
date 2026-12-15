---
title: "PVRLoader"
sidebar_label: "PVRLoader"
description: "Loads PVRTC compressed textures from PowerVR container files (.pvr)."
---

```swift title="Declaration"
open class PVRLoader: CompressedTextureLoader
```

Loads PVRTC compressed textures from PowerVR container files (`.pvr`).

Both PVR v3 and PVR v2 containers are supported for RGB and RGBA PVRTC
2-bpp and 4-bpp data, including mip levels and six-face cubemaps. The
returned texture data is decoded into the format constants
`RGB_PVRTC_2BPPV1_Format`, `RGBA_PVRTC_2BPPV1_Format`,
`RGB_PVRTC_4BPPV1_Format`, and `RGBA_PVRTC_4BPPV1_Format`.

```js
const loader = new PVRLoader();

const map = loader.load( 'textures/compressed/disturb_4bpp_rgb.pvr' );
map.colorSpace = THREE.SRGBColorSpace; // only for color textures
```

```swift
let loader = PVRLoader()

let map = loader.load("textures/compressed/disturb_4bpp_rgb.pvr")
map.colorSpace = SRGBColorSpace // only for color textures
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### parse

```swift title="Declaration"
public override func parse(_ buffer: Data, _ loadMipmaps: Bool = true) throws -> TexData
```

Parses PVRTC texture data.

```js
const texData = loader.parse( buffer, true );
```

```swift
let texData = try loader.parse(data, true)
```

Defined in `Sources/ThreeLoaders/Textures/PVRLoader.swift` and module `ThreeLoaders`.

