---
title: "ImageLoader"
sidebar_label: "ImageLoader"
description: "Loads images from URLs or local files and decodes them into ImageSource values."
---

```swift title="Declaration"
open class ImageLoader: Loader
```

Loads images from URLs or local files and decodes them into `ImageSource` values.

The browser `HTMLImageElement` pathway is replaced with `ImageIO` and
`CoreGraphics`. The loaded image is an `ImageSource` wrapping a `CGImage`.

```js
const loader = new THREE.ImageLoader();
const image = await loader.loadAsync( 'image.png' );
```

```swift
let loader = ImageLoader()
let image = try await loader.loadAsync("image.png") as? ImageSource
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
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading the image at the given URL.

Progress events are not supported by `ImageLoader`, matching Three.js.

```js
loader.load( 'image.png', ( image ) => console.log( image.width ) );
```

```swift
loader.load("image.png") { image in
    print(image.size.width)
}
```

### load (2)

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((ImageSource) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading the image at the given URL and delivers an `ImageSource`.

```js
loader.load( 'image.png', ( image ) => console.log( image ) );
```

```swift
loader.load("image.png") { image in
    print(image.size.width, image.size.height)
}
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads the image at the given URL asynchronously.

```js
const image = await loader.loadAsync( 'image.png' );
```

```swift
let image = try await loader.loadAsync("image.png") as? ImageSource
```

Defined in `Sources/ThreeLoaders/Data/ImageLoader.swift` and module `ThreeLoaders`.

