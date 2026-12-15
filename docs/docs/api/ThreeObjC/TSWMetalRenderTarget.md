---
title: "TSWMetalRenderTarget"
sidebar_label: "TSWMetalRenderTarget"
description: "Public class TSWMetalRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalRenderTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    width: Int,
    height: Int,
    pixelFormat: MTLPixelFormat,
    depthFormat: MTLPixelFormat,
    generateMipmaps: Bool,
    sampleCount: Int,
) throws
```

### init (2)

```swift title="Declaration"
public convenience init(width: Int, height: Int) throws
```

## Properties

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### pixelFormat

```swift title="Declaration"
@objc public var pixelFormat: MTLPixelFormat
```

### depthFormat

```swift title="Declaration"
@objc public var depthFormat: MTLPixelFormat
```

### generateMipmaps

```swift title="Declaration"
@objc public var generateMipmaps: Bool
```

### sampleCount

```swift title="Declaration"
@objc public var sampleCount: Int
```

### depthTextureView

```swift title="Declaration"
@objc public var depthTextureView: TSWTexture?
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

## Methods

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### readbackRGBA8Async

```swift title="Declaration"
public func readbackRGBA8Async(
    using commandQueue: any MTLCommandQueue,
    completion: @escaping ([UInt8]?, NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

