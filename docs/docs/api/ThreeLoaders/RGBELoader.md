---
title: "RGBELoader"
sidebar_label: "RGBELoader"
description: "Deprecated alias for HDRLoader."
---

```swift title="Declaration"
open class RGBELoader: HDRLoader
```

Deprecated alias for `HDRLoader`.

Three.js keeps `RGBELoader` as a thin subclass of `HDRLoader` with the
same parsing and loading behavior.

```js
const loader = new RGBELoader();
const texture = await loader.loadAsync( 'texture.hdr' );
```

```swift
let loader = RGBELoader()
let texture = try await loader.loadAsync("texture.hdr") as? DataTexture
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

Defined in `Sources/ThreeLoaders/Textures/HDRLoader.swift` and module `ThreeLoaders`.

