---
title: "OffscreenMetalCanvas"
sidebar_label: "OffscreenMetalCanvas"
description: "A headless render canvas backed by a 2D Metal texture."
---

```swift title="Declaration"
public final class OffscreenMetalCanvas: MetalCanvas
```

A headless render canvas backed by a 2D Metal texture.

## Initializers

### init

```swift title="Declaration"
public init(
    device: any MTLDevice,
    width: Int,
    height: Int,
    pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
    storageMode: MTLStorageMode = .private,
    sampleCount: Int = 1,
) throws
```

Creates an offscreen canvas with an RGBA8-compatible render target.

- Parameters:
  - device: The Metal device used to create the texture.
  - width: The render target width in pixels; must be positive.
  - height: The render target height in pixels; must be positive.
  - pixelFormat: The color attachment pixel format. Defaults to `.bgra8Unorm_srgb`.
  - storageMode: The texture storage mode. Defaults to `.private`.
  - sampleCount: The MSAA sample count. Supports `1`, `2`, `4`, and `8` when the
    device supports that sample count. Defaults to `1`.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The Metal device that owns the render target texture.

### pixelFormat

```swift title="Declaration"
public let pixelFormat: MTLPixelFormat
```

The color attachment pixel format of the render target.

### storageMode

```swift title="Declaration"
public let storageMode: MTLStorageMode
```

The storage mode of the render target texture.

### sampleCount

```swift title="Declaration"
public let sampleCount: Int
```

The number of multisample samples per pixel. Values greater than `1` render into a
multisample color texture and resolve into the readable render target texture.

### texture

```swift title="Declaration"
public private(set) var texture: any MTLTexture
```

The render target texture, recreated when the canvas size changes.

For multisampled canvases this is the single-sample resolve texture.

### width

```swift title="Declaration"
public var width: Int
```

The width of the render target in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the render target in pixels.

### drawableSize

```swift title="Declaration"
public var drawableSize: CGSize
```

The drawable size in pixels. Setting a new size recreates the render target texture.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
```

Creates a render pass descriptor targeting the offscreen texture.

### readbackRGBA8

```swift title="Declaration"
public func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8]
```

Reads the render target into tightly packed RGBA8 pixel bytes.

The texture is blitted into a shared buffer with a 256-byte aligned bytes-per-row
stride, then converted from the canvas pixel format to RGBA8 order. Supported formats
are `.bgra8Unorm`, `.bgra8Unorm_srgb`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and
`.rgba16Float`.

### readbackRGBA8Async

```swift title="Declaration"
public func readbackRGBA8Async(using commandQueue: any MTLCommandQueue) async throws -> [UInt8]
```

Asynchronously reads the render target into tightly packed RGBA8 pixel bytes.

Defined in `Sources/ThreeRenderMetal/Platform/MetalCanvas.swift` and module `ThreeRenderMetal`.

