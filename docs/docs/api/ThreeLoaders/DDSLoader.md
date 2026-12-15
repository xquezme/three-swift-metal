---
title: "DDSLoader"
sidebar_label: "DDSLoader"
description: "A loader for S3TC compressed DDS textures."
---

```swift title="Declaration"
open class DDSLoader: CompressedTextureLoader
```

A loader for S3TC compressed DDS textures.

```js
const loader = new DDSLoader();
const map = loader.load( 'textures/compressed/disturb_dxt1_nomip.dds' );
```

```swift
let loader = DDSLoader()
let map = loader.load("textures/compressed/disturb_dxt1_nomip.dds")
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

Parses a DDS container into compressed or uncompressed texture data.

Defined in `Sources/ThreeLoaders/Textures/DDSLoader.swift` and module `ThreeLoaders`.

