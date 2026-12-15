---
title: "TSWOffscreenMetalCanvas"
sidebar_label: "TSWOffscreenMetalCanvas"
description: "Public class TSWOffscreenMetalCanvas in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOffscreenMetalCanvas: NSObject, TSWMetalCanvas
```

## Initializers

### init

```swift title="Declaration"
public init(
    device: any MTLDevice,
    width: Int,
    height: Int,
    pixelFormat: MTLPixelFormat,
    storageMode: MTLStorageMode,
    sampleCount: Int,
) throws
```

### init (2)

```swift title="Declaration"
public convenience init(device: any MTLDevice, width: Int, height: Int) throws
```

## Properties

### device

```swift title="Declaration"
@objc public var device: any MTLDevice
```

### pixelFormat

```swift title="Declaration"
@objc public var pixelFormat: MTLPixelFormat
```

### storageMode

```swift title="Declaration"
@objc public var storageMode: MTLStorageMode
```

### sampleCount

```swift title="Declaration"
@objc public var sampleCount: Int
```

### texture

```swift title="Declaration"
@objc public var texture: any MTLTexture
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### drawableSize

```swift title="Declaration"
@objc public var drawableSize: CGSize
```

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

### present

```swift title="Declaration"
public func present(commandBuffer: any MTLCommandBuffer)
```

### readbackRGBA8

```swift title="Declaration"
public func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8]
```

### readbackRGBA8Async

```swift title="Declaration"
public func readbackRGBA8Async(
    using commandQueue: any MTLCommandQueue,
    completion: @escaping ([UInt8]?, NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

