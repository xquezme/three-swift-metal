---
title: "TSWMTKViewCanvas"
sidebar_label: "TSWMTKViewCanvas"
description: "Public class TSWMTKViewCanvas in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMTKViewCanvas: NSObject, TSWMetalCanvas
```

## Initializers

### init

```swift title="Declaration"
public init(view: MTKView)
```

## Properties

### view

```swift title="Declaration"
@objc public var view: MTKView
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

