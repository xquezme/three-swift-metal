---
title: "CubeTextureLoader"
sidebar_label: "CubeTextureLoader"
description: "Loads a cube texture from six face images."
---

```swift title="Declaration"
open class CubeTextureLoader: Loader
```

Loads a cube texture from six face images.

Faces are specified in the order positive-x, negative-x, positive-y,
negative-y, positive-z, negative-z. Images are loaded through `ImageLoader`,
and the cube texture uses `SRGBColorSpace` by default.

```js
const loader = new THREE.CubeTextureLoader().setPath( 'textures/cubeMaps/' );
const cubeTexture = await loader.loadAsync( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
scene.background = cubeTexture;
```

```swift
let loader = CubeTextureLoader().setPath("textures/cubeMaps/")
let cubeTexture = try await loader.loadAsync(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
scene.background = cubeTexture
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ urls: [String],
    _ onLoad: ((CubeTexture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
) -> CubeTexture
```

Starts loading the six cube texture faces and returns the cube texture object.

```js
const cubeTexture = loader.load( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
```

```swift
let cubeTexture = loader.load(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ urls: [String],
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> CubeTexture
```

Loads the six cube texture faces asynchronously.

```js
const cubeTexture = await loader.loadAsync( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
```

```swift
let cubeTexture = try await loader.loadAsync(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
```

### loadAsync (2)

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads a single URL asynchronously; cube textures require six face URLs.

Defined in `Sources/ThreeLoaders/Textures/CubeTextureLoader.swift` and module `ThreeLoaders`.

