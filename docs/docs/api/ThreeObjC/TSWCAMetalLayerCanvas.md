---
title: "TSWCAMetalLayerCanvas"
sidebar_label: "TSWCAMetalLayerCanvas"
description: "Public class TSWCAMetalLayerCanvas in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCAMetalLayerCanvas: NSObject, TSWMetalCanvas
```

## Initializers

### init

```swift title="Declaration"
public init(layer: CAMetalLayer)
```

### init (2)

```swift title="Declaration"
public override init()
```

### init (3)

```swift title="Declaration"
public convenience init(
    pixelFormat: MTLPixelFormat,
    device: (any MTLDevice)?,
    maximumDrawableCount: Int,
    displaySyncEnabled: Bool,
    allowsNextDrawableTimeout: Bool,
)
```

## Properties

### layer

```swift title="Declaration"
@objc public var layer: CAMetalLayer
```

### drawableSize

```swift title="Declaration"
@objc public var drawableSize: CGSize
```

### pixelFormat

```swift title="Declaration"
@objc public var pixelFormat: MTLPixelFormat
```

### sampleCount

```swift title="Declaration"
@objc public var sampleCount: Int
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

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

