---
title: "CAMetalLayerCanvas"
sidebar_label: "CAMetalLayerCanvas"
description: "A Metal canvas that acquires drawables and presents frames through a CAMetalLayer."
---

```swift title="Declaration"
public final class CAMetalLayerCanvas: MetalCanvas
```

A Metal canvas that acquires drawables and presents frames through a `CAMetalLayer`.

## Initializers

### init

```swift title="Declaration"
public init(layer: CAMetalLayer)
```

Creates a canvas around an existing layer.

### init (2)

```swift title="Declaration"
public convenience init(
    pixelFormat: MTLPixelFormat = .bgra8Unorm,
    device: (any MTLDevice)? = nil,
    maximumDrawableCount: Int = 3,
    displaySyncEnabled: Bool = true,
    allowsNextDrawableTimeout: Bool = false,
)
```

Creates a canvas around a new layer with the given pixel format and optional device.

- Parameters:
  - pixelFormat: The color attachment pixel format.
  - device: The Metal device used by the layer.
  - maximumDrawableCount: The maximum number of drawables in flight. Defaults to 3.
  - displaySyncEnabled: Whether presentation synchronizes with the display. Defaults to true.
  - allowsNextDrawableTimeout: Whether `nextDrawable()` may time out. Defaults to false.

## Properties

### layer

```swift title="Declaration"
public let layer: CAMetalLayer
```

The layer that owns the drawable surface.

### drawableSize

```swift title="Declaration"
public var drawableSize: CGSize
```

The drawable size in pixels, forwarded to the layer.

### pixelFormat

```swift title="Declaration"
public var pixelFormat: MTLPixelFormat
```

The color attachment pixel format, forwarded to the layer.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

Acquires the next drawable and creates a render pass descriptor targeting it.

### present

```swift title="Declaration"
public func present(commandBuffer: any MTLCommandBuffer)
```

Presents the drawable acquired by the latest render pass descriptor.

Defined in `Sources/ThreeRenderMetal/Platform/MetalCanvas.swift` and module `ThreeRenderMetal`.

