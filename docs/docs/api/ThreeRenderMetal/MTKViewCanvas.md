---
title: "MTKViewCanvas"
sidebar_label: "MTKViewCanvas"
description: "A MetalCanvas backed by an MTKView."
---

```swift title="Declaration"
public final class MTKViewCanvas: MetalCanvas
```

A `MetalCanvas` backed by an `MTKView`.

The view owns its drawable and multisample configuration; the canvas hands the view's
current render pass descriptor to `MetalRenderer` and presents the acquired drawable.

## Initializers

### init

```swift title="Declaration"
public init(view: MTKView)
```

Creates a canvas backed by an existing MetalKit view.

## Properties

### view

```swift title="Declaration"
public let view: MTKView
```

The underlying MetalKit view.

### drawableSize

```swift title="Declaration"
public var drawableSize: CGSize
```

The drawable size in pixels.

### pixelFormat

```swift title="Declaration"
public var pixelFormat: MTLPixelFormat
```

The color attachment pixel format of the view.

### sampleCount

```swift title="Declaration"
public var sampleCount: Int
```

The multisample sample count of the view.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

Returns the view's current render pass descriptor configured with the clear color.

### present

```swift title="Declaration"
public func present(commandBuffer: any MTLCommandBuffer)
```

Presents the drawable associated with the latest render pass descriptor.

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformView.swift` and module `ThreeRenderMetal`.

