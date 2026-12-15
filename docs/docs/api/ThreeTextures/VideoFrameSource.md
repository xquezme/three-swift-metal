---
title: "VideoFrameSource"
sidebar_label: "VideoFrameSource"
description: "A native video frame source for VideoTexture."
---

```swift title="Declaration"
public final class VideoFrameSource
```

A native video frame source for `VideoTexture`.

A source can read frames from an `AVPlayerItemVideoOutput` or hold a pixel buffer supplied directly.

```js
const video = document.getElementById( 'video' );
const texture = new THREE.VideoTexture( video );
```

```swift
let source = VideoFrameSource( videoOutput )
let texture = VideoTexture(source)
```

## Initializers

### init

```swift title="Declaration"
public init(_ output: AVPlayerItemVideoOutput? = nil)
```

## Properties

### output

```swift title="Declaration"
public let output: AVPlayerItemVideoOutput?
```

The player item video output that supplies frames, if any.

### pixelBuffer

```swift title="Declaration"
public var pixelBuffer: CVPixelBuffer?
```

The most recent pixel buffer.

### width

```swift title="Declaration"
public var width: Int
```

The width of the current frame in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the current frame in pixels.

## Methods

### setFrame

```swift title="Declaration"
public func setFrame(_ pixelBuffer: CVPixelBuffer?)
```

Sets the current frame from a pixel buffer.

### hasNewPixelBuffer

```swift title="Declaration"
public func hasNewPixelBuffer(forItemTime itemTime: CMTime) -> Bool
```

Returns whether the video output has a new pixel buffer for the given item time.

### copyPixelBuffer

```swift title="Declaration"
public func copyPixelBuffer(
    forItemTime itemTime: CMTime,
    itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
) -> CVPixelBuffer?
```

Copies the pixel buffer for the given item time.

### update

```swift title="Declaration"
public func update(
    at itemTime: CMTime,
    itemTimeForDisplay: UnsafeMutablePointer<CMTime>? = nil,
) -> Bool
```

Reads a new frame from the video output when one is available.

Defined in `Sources/ThreeTextures/Sources/VideoFrameSource.swift` and module `ThreeTextures`.

