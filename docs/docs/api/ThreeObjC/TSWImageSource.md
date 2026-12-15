---
title: "TSWImageSource"
sidebar_label: "TSWImageSource"
description: "Public class TSWImageSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWImageSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### size

```swift title="Declaration"
@objc public var size: TSWImageDimensions
```

### cgImage

```swift title="Declaration"
@objc public var cgImage: CGImage?
```

### pixelBuffer

```swift title="Declaration"
@objc public var pixelBuffer: CVPixelBuffer?
```

### data

```swift title="Declaration"
@objc public var data: Data?
```

### canvas

```swift title="Declaration"
@objc public var canvas: TSWCanvas2D?
```

### video

```swift title="Declaration"
@objc public var video: TSWVideoFrameSource?
```

### images

```swift title="Declaration"
@objc public var images: [TSWImageSource]
```

## Methods

### cgImageSource

```swift title="Declaration"
public static func cgImageSource(_ image: CGImage) -> TSWImageSource
```

### pixelBufferSource

```swift title="Declaration"
public static func pixelBufferSource(_ buffer: CVPixelBuffer) -> TSWImageSource
```

### dataSource

```swift title="Declaration"
public static func dataSource(_ data: Data, width: Int, height: Int, depth: Int) -> TSWImageSource
```

### dimensionsSource

```swift title="Declaration"
public static func dimensionsSource(_ dimensions: TSWImageDimensions) -> TSWImageSource
```

### canvasSource

```swift title="Declaration"
public static func canvasSource(_ canvas: TSWCGContextCanvas) -> TSWImageSource
```

### videoSource

```swift title="Declaration"
public static func videoSource(_ source: TSWVideoFrameSource) -> TSWImageSource
```

### imagesSource

```swift title="Declaration"
public static func imagesSource(_ images: [TSWImageSource]) -> TSWImageSource
```

Defined in `Sources/ThreeObjC/Materials/TSWTextureControlsFacades.swift` and module `ThreeObjC`.

