---
title: "VideoTexture"
sidebar_label: "VideoTexture"
description: "A texture backed by a video frame source."
---

```swift title="Declaration"
open class VideoTexture: Texture
```

A texture backed by a video frame source.

Frames come from an `AVPlayerItemVideoOutput` or from pixel buffers supplied through
`VideoFrameSource`.

```js
const video = document.getElementById( 'video' );
const texture = new THREE.VideoTexture( video );
texture.minFilter = THREE.LinearFilter;
texture.generateMipmaps = false;
```

```swift
let texture = VideoTexture(VideoFrameSource(videoOutput))
texture.minFilter = LinearFilter
texture.generateMipmaps = false
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ video: VideoFrameSource? = nil,
    _ mapping: TextureMapping = UVMapping,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = LinearFilter,
    _ minFilter: TextureFilter = LinearFilter,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Methods

### update

```swift title="Declaration"
open func update()
```

Marks the texture for upload when a new frame is available.

The renderer calls this when a video source does not notify the texture about new frames.

### update (2)

```swift title="Declaration"
open func update(
    at itemTime: CMTime,
    itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
) -> Bool
```

Reads a frame from the video output and marks the texture for upload when one is available.

Defined in `Sources/ThreeTextures/Sources/VideoTexture.swift` and module `ThreeTextures`.

