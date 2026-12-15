---
title: "TSWMetalCanvas"
sidebar_label: "TSWMetalCanvas"
description: "Public protocol TSWMetalCanvas in ThreeObjC."
---

```swift title="Declaration"
public protocol TSWMetalCanvas: AnyObject
```

## Properties

### drawableSize

```swift title="Declaration"
@objc var drawableSize: CGSize
```

### pixelFormat

```swift title="Declaration"
@objc var pixelFormat: MTLPixelFormat
```

### sampleCount

```swift title="Declaration"
@objc var sampleCount: Int
```

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

### present

```swift title="Declaration"
func present(commandBuffer: any MTLCommandBuffer)
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

