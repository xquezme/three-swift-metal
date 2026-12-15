---
title: "ImageSource"
sidebar_label: "ImageSource"
description: "A native image that can back a texture."
---

```swift title="Declaration"
public enum ImageSource: Sendable
```

A native image that can back a texture.

The image sources replace browser DOM image types with CoreGraphics, CoreVideo, and raw data storage.
A source can be shared across textures through `TextureSource`.

```js
const texture = new THREE.Texture( image );
texture.image = image;
```

```swift
let texture = Texture(.cgImage(cgImage))
texture.image = .cgImage(cgImage)
```

## Enumeration Cases

### cgImage

```swift title="Declaration"
case cgImage(CGImage)
```

A CoreGraphics image.

### pixelBuffer

```swift title="Declaration"
case pixelBuffer(CVPixelBuffer)
```

A CoreVideo pixel buffer.

### data

```swift title="Declaration"
case data(Data, width: Int, height: Int, depth: Int = 0)
```

Raw pixel bytes with their dimensions.

### typedArray

```swift title="Declaration"
case typedArray(TypedArray?, width: Int, height: Int, depth: Int = 0)
```

A typed numeric buffer with its dimensions.

### dimensions

```swift title="Declaration"
case dimensions(ImageDimensions)
```

Dimensions without pixel storage, used by depth and compressed textures.

### canvas

```swift title="Declaration"
case canvas(any Canvas2D)
```

A two-dimensional drawing surface.

### video

```swift title="Declaration"
case video(VideoFrameSource)
```

A video frame source backed by an `AVPlayerItemVideoOutput` or supplied pixel buffers.

### images

```swift title="Declaration"
case images([ImageSource])
```

An ordered list of face or layer images.

### compressedCube

```swift title="Declaration"
case compressedCube([CompressedTexture])
```

An ordered list of compressed cube face textures.

## Properties

### size

```swift title="Declaration"
public var size: ImageDimensions
```

The pixel dimensions reported by this source.

Defined in `Sources/ThreeTextures/Sources/ImageSource.swift` and module `ThreeTextures`.

