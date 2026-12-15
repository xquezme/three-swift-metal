---
title: "ImageBitmapOptions"
sidebar_label: "ImageBitmapOptions"
description: "Options configuring how an image bitmap is decoded."
---

```swift title="Declaration"
public struct ImageBitmapOptions: Sendable, Equatable
```

Options configuring how an image bitmap is decoded.

This mirrors the `options` object accepted by the browser `createImageBitmap`
API. Native decoding applies `resizeWidth`/`resizeHeight` through ImageIO
thumbnails and `imageOrientation: "flipY"` by flipping the decoded image.
`premultiplyAlpha` and `colorSpaceConversion` are retained for translation
but do not alter CoreGraphics pixel storage.

```js
const loader = new THREE.ImageBitmapLoader();
loader.setOptions( { premultiplyAlpha: 'none', resizeWidth: 128 } );
```

```swift
let loader = ImageBitmapLoader()
loader.setOptions(ImageBitmapOptions(premultiplyAlpha: "none", resizeWidth: 128))
```

## Initializers

### init

```swift title="Declaration"
public init(
    imageOrientation: String? = nil,
    premultiplyAlpha: String? = "none",
    colorSpaceConversion: String? = nil,
    resizeWidth: Int? = nil,
    resizeHeight: Int? = nil,
    resizeQuality: String? = nil
)
```

Creates image bitmap options.

The default alpha setting matches Three.js: `premultiplyAlpha: "none"`.

## Properties

### imageOrientation

```swift title="Declaration"
public var imageOrientation: String?
```

The image orientation hint.

### premultiplyAlpha

```swift title="Declaration"
public var premultiplyAlpha: String?
```

The alpha premultiplication hint.

### colorSpaceConversion

```swift title="Declaration"
public var colorSpaceConversion: String?
```

The color-space conversion hint.

### resizeWidth

```swift title="Declaration"
public var resizeWidth: Int?
```

The target decode width.

### resizeHeight

```swift title="Declaration"
public var resizeHeight: Int?
```

The target decode height.

### resizeQuality

```swift title="Declaration"
public var resizeQuality: String?
```

The decoder quality hint.

Defined in `Sources/ThreeLoaders/ImageBitmapLoader.swift` and module `ThreeLoaders`.

