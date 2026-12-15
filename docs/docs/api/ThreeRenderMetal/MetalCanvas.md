---
title: "MetalCanvas"
sidebar_label: "MetalCanvas"
description: "A render destination that MetalRenderer draws into."
---

```swift title="Declaration"
public protocol MetalCanvas: AnyObject
```

A render destination that `MetalRenderer` draws into.

## Properties

### drawableSize

```swift title="Declaration"
var drawableSize: CGSize
```

The size of the drawable surface in pixels.

### pixelFormat

```swift title="Declaration"
var pixelFormat: MTLPixelFormat
```

The color attachment pixel format used by the canvas.

### sampleCount

```swift title="Declaration"
var sampleCount: Int
```

The number of multisample samples per pixel used by the canvas.

### sampleCount (2)

```swift title="Declaration"
public var sampleCount: Int
```

The number of multisample samples per pixel used by the canvas.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

Creates a render pass descriptor for the next frame, cleared to `clearColor`.

Returns `nil` when the canvas cannot currently provide a drawable.

### present

```swift title="Declaration"
func present(commandBuffer: any MTLCommandBuffer)
```

Schedules presentation of the drawable acquired for the latest render pass.

### present (2)

```swift title="Declaration"
public func present(commandBuffer: any MTLCommandBuffer)
```

Defined in `Sources/ThreeRenderMetal/Platform/MetalCanvas.swift` and module `ThreeRenderMetal`.

