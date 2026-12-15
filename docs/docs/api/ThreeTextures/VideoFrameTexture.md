---
title: "VideoFrameTexture"
sidebar_label: "VideoFrameTexture"
description: "A texture updated explicitly with video frames."
---

```swift title="Declaration"
open class VideoFrameTexture: VideoTexture
```

A texture updated explicitly with video frames.

`VideoFrameTexture` is the native equivalent of the browser video frame texture: each frame is
supplied as a `CVPixelBuffer` through `setFrame(_:)` instead of being read from a video output.

```js
const texture = new THREE.VideoFrameTexture();
texture.setFrame( frame );
```

```swift
let texture = VideoFrameTexture()
texture.setFrame(pixelBuffer)
```

## Initializers

### init

```swift title="Declaration"
public init(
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
public override func update()
```

Frames are supplied through `setFrame(_:)`, so frame polling is a no-op.

### setFrame

```swift title="Declaration"
public func setFrame(_ frame: CVPixelBuffer)
```

Sets the current frame and marks the texture for upload.

Defined in `Sources/ThreeTextures/Sources/VideoFrameTexture.swift` and module `ThreeTextures`.

