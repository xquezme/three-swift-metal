---
title: "TIFFLoader"
sidebar_label: "TIFFLoader"
description: "A loader for TIFF texture data."
---

```swift title="Declaration"
open class TIFFLoader: DataTextureLoader
```

A loader for TIFF texture data.

```js
const loader = new TIFFLoader();
const texture = await loader.loadAsync( 'textures/tiff/crate_lzw.tif' );
```

```swift
let loader = TIFFLoader()
let texture = try await loader.loadAsync("textures/tiff/crate_lzw.tif") as? DataTexture
```

## Methods

### parse

```swift title="Declaration"
public override func parse(_ buffer: Data) throws -> TexData
```

Parses TIFF bytes into RGBA pixel data.

Defined in `Sources/ThreeLoaders/Textures/TIFFLoader.swift` and module `ThreeLoaders`.

