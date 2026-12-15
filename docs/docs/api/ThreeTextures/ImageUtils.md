---
title: "ImageUtils"
sidebar_label: "ImageUtils"
description: "Utility helpers for native image sources."
---

```swift title="Declaration"
public final class ImageUtils
```

Utility helpers for native image sources.

Browser canvas and image element helpers map to `ImageSource`, `CGImage`, and `Canvas2D`.

```js
const dataURL = THREE.ImageUtils.getDataURL( image );
```

```swift
let dataURL = ImageUtils.getDataURL(image)
```

## Methods

### getDataURL

```swift title="Declaration"
public static func getDataURL(_ image: ImageSource, type: String = "image/png") -> String?
```

Returns a data URI containing a representation of the given image source.

Supports `cgImage`, `canvas`, `data` (RGBA8 or RGB8 bytes), `typedArray`
(byte or float RGBA/RGB components), and image lists through their first entry.
Returns `nil` for sources that cannot be decoded or encoded.

### getDataURL (2)

```swift title="Declaration"
public static func getDataURL(_ image: CGImage, type: String = "image/png") -> String?
```

Returns a data URI containing a representation of the given CoreGraphics image.

### sRGBToLinear

```swift title="Declaration"
public static func sRGBToLinear(_ image: ImageSource) -> ImageSource
```

Converts the given sRGB image source to linear color space.

`cgImage`, `canvas`, and `images` are redrawn into an RGBA8 sRGB bitmap and converted
with the sRGB electro-optical transfer function. `data` bytes are treated as 8-bit
sRGB channels; `typedArray` values are treated as bytes for integer kinds and as
normalized floats otherwise. Alpha channels are left unchanged.

Defined in `Sources/ThreeTextures/Utilities/ImageUtils.swift` and module `ThreeTextures`.

