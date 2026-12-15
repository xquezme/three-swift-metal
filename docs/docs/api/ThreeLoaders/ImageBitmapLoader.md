---
title: "ImageBitmapLoader"
sidebar_label: "ImageBitmapLoader"
description: "Loads images asynchronously into ImageSource values."
---

```swift title="Declaration"
open class ImageBitmapLoader: Loader
```

Loads images asynchronously into `ImageSource` values.

The browser `createImageBitmap()` pathway is replaced with `ImageIO` and
`CoreGraphics`. The result is an `ImageSource` wrapping a `CGImage`.

```js
const loader = new THREE.ImageBitmapLoader();
loader.setOptions( { imageOrientation: 'flipY' } );
const imageBitmap = await loader.loadAsync( 'image.png' );
const texture = new THREE.Texture( imageBitmap );
```

```swift
let loader = ImageBitmapLoader()
loader.setOptions(ImageBitmapOptions(imageOrientation: "flipY"))
let imageBitmap = try await loader.loadAsync("image.png") as? ImageSource
let texture = Texture(imageBitmap)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### options

```swift title="Declaration"
public var options: ImageBitmapOptions = ImageBitmapOptions()
```

Options applied while decoding the image.

## Methods

### setOptions

```swift title="Declaration"
public func setOptions(_ options: ImageBitmapOptions) -> Self
```

Sets the image decoding options.

```js
loader.setOptions( { premultiplyAlpha: 'none' } );
```

```swift
loader.setOptions(ImageBitmapOptions(premultiplyAlpha: "none"))
```

### load

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading the image bitmap at the given URL.

```js
loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
```

```swift
loader.load("image.png") { imageBitmap in
    print(imageBitmap.size.width)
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

Starts loading the image bitmap at the given URL and delivers an `ImageSource`.

```js
loader.load( 'image.png', ( imageBitmap ) => console.log( imageBitmap ) );
```

```swift
loader.load("image.png") { imageBitmap in
    print(imageBitmap.size.width, imageBitmap.size.height)
}
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads the image bitmap at the given URL asynchronously.

```js
const imageBitmap = await loader.loadAsync( 'image.png' );
```

```swift
let imageBitmap = try await loader.loadAsync("image.png") as? ImageSource
```

### abort

```swift title="Declaration"
open override func abort() -> Self
```

Aborts ongoing fetch requests.

```js
loader.abort();
```

```swift
loader.abort()
```

Defined in `Sources/ThreeLoaders/Data/ImageBitmapLoader.swift` and module `ThreeLoaders`.

