---
title: "HDRCubeTextureLoader"
sidebar_label: "HDRCubeTextureLoader"
description: "Loads a cube texture from six Radiance HDR faces."
---

```swift title="Declaration"
open class HDRCubeTextureLoader: Loader
```

Loads a cube texture from six Radiance HDR faces.

```js
const loader = new HDRCubeTextureLoader().setPath( 'textures/cube/pisaHDR/' );
const cubeTexture = await loader.loadAsync( [ 'px.hdr', 'nx.hdr', 'py.hdr', 'ny.hdr', 'pz.hdr', 'nz.hdr' ] );
```

```swift
let loader = HDRCubeTextureLoader().setPath("textures/cube/pisaHDR/")
let cubeTexture = try await loader.loadAsync(["px.hdr", "nx.hdr", "py.hdr", "ny.hdr", "pz.hdr", "nz.hdr"])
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

### hdrLoader

```swift title="Declaration"
public var hdrLoader: HDRLoader
```

## Methods

### setDataType

```swift title="Declaration"
public func setDataType(_ value: TextureDataType) -> Self
```

### load

```swift title="Declaration"
public func load(
    _ urls: [String],
    _ onLoad: ((CubeTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
) -> CubeTexture
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ urls: [String],
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> CubeTexture
```

### loadAsync (2)

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Defined in `Sources/ThreeLoaders/Textures/HDRCubeTextureLoader.swift` and module `ThreeLoaders`.

