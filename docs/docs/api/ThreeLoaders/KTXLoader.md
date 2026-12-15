---
title: "KTXLoader"
sidebar_label: "KTXLoader"
description: "A loader for KTX 1 compressed textures."
---

```swift title="Declaration"
open class KTXLoader: CompressedTextureLoader
```

A loader for KTX 1 compressed textures.

```js
const loader = new KTXLoader();
const map = loader.load( 'textures/compressed/lensflare_ASTC8x8.ktx' );
```

```swift
let loader = KTXLoader()
let map = loader.load("textures/compressed/lensflare_ASTC8x8.ktx")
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

Parses a KTX 1 container into compressed texture data.

Defined in `Sources/ThreeLoaders/Textures/KTXLoader.swift` and module `ThreeLoaders`.

