---
title: "TextureLoader"
sidebar_label: "TextureLoader"
description: "Loads textures from image URLs or local files."
---

```swift title="Declaration"
open class TextureLoader: Loader
```

Loads textures from image URLs or local files.

Images are loaded through `ImageLoader`. The returned `Texture` is created
immediately and is populated once the image finishes loading.

```js
const loader = new THREE.TextureLoader();
const texture = await loader.loadAsync( 'textures/land_ocean_ice_cloud_2048.jpg' );
const material = new THREE.MeshBasicMaterial( { map: texture } );
```

```swift
let loader = TextureLoader()
let texture = try await loader.loadAsync("textures/land_ocean_ice_cloud_2048.jpg") as? Texture
let material = MeshBasicMaterial(parameters: .init(map: texture))
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)?,
    _ onProgress: ((Loader.Progress) -> Void)?,
    _ onError: ((Error) -> Void)?,
)
```

Starts loading the texture at the given URL.

```js
const texture = loader.load( 'textures/land_ocean_ice_cloud_2048.jpg' );
```

```swift
let texture = loader.load("textures/land_ocean_ice_cloud_2048.jpg")
```

### load (2)

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Texture) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
) -> Texture
```

Starts loading the texture at the given URL and returns the texture object.

```js
const texture = loader.load( 'texture.png', ( loaded ) => console.log( loaded.image ) );
```

```swift
let texture = loader.load("texture.png") { loaded in
    print(loaded.width, loaded.height)
}
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads the texture at the given URL asynchronously.

```js
const texture = await loader.loadAsync( 'texture.png' );
```

```swift
let texture = try await loader.loadAsync("texture.png") as? Texture
```

Defined in `Sources/ThreeLoaders/Textures/TextureLoader.swift` and module `ThreeLoaders`.

