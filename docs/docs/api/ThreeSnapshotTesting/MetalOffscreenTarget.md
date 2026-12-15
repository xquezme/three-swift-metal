---
title: "MetalOffscreenTarget"
sidebar_label: "MetalOffscreenTarget"
description: "Owns an offscreen Metal texture and command queue for clear-pass rendering and readback."
---

```swift title="Declaration"
public final class MetalOffscreenTarget
```

Owns an offscreen Metal texture and command queue for clear-pass rendering and readback.

## Initializers

### init

```swift title="Declaration"
public init(
    width: Int,
    height: Int,
    device: MTLDevice? = nil,
    pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
) throws
```

Creates an offscreen render target.

Uses `MTLCreateSystemDefaultDevice()` when `device` is nil. The texture defaults to
`.bgra8Unorm_srgb` with render-target usage and private storage.
Throws `MetalSnapshotError.noDevice` when no device is available,
`MetalSnapshotError.textureCreationFailed` for non-positive dimensions or texture allocation
failure, and `MetalSnapshotError.commandBufferFailed` when the command queue cannot be created.

## Properties

### device

```swift title="Declaration"
public let device: MTLDevice
```

The Metal device used to create all resources.

### texture

```swift title="Declaration"
public let texture: MTLTexture
```

The offscreen color texture rendered into and read back from.

### commandQueue

```swift title="Declaration"
public let commandQueue: MTLCommandQueue
```

The command queue that submits clear and readback work.

### width

```swift title="Declaration"
public let width: Int
```

Texture width in pixels.

### height

```swift title="Declaration"
public let height: Int
```

Texture height in pixels.

### pixelFormat

```swift title="Declaration"
public let pixelFormat: MTLPixelFormat
```

Pixel format of the offscreen texture and its readback.

## Methods

### makeRenderPassDescriptor

```swift title="Declaration"
public func makeRenderPassDescriptor(clearColor: MetalClearColor) -> MTLRenderPassDescriptor
```

Builds a render pass descriptor that clears this target's texture to `clearColor`.

### renderClearPass

```swift title="Declaration"
public func renderClearPass(clearColor: MetalClearColor) throws
```

Encodes and submits a render pass that clears the offscreen texture, then waits for completion.

Throws `MetalSnapshotError.commandBufferFailed` when the command buffer or render encoder
cannot be created or the pass does not complete successfully.

### readPixels

```swift title="Declaration"
public func readPixels() throws -> SnapshotBitmap
```

Reads the offscreen texture back as an RGBA8 premultiplied sRGB bitmap.

### readPixels (2)

```swift title="Declaration"
public func readPixels(from texture: MTLTexture) throws -> SnapshotBitmap
```

Reads `texture` back as an RGBA8 premultiplied sRGB bitmap.

Blits the texture into a 256-byte-row-aligned shared buffer, copies the used rows, and
converts BGRA or RGBA texel ordering into RGBA channel order. Supports `.bgra8Unorm`,
`.bgra8Unorm_srgb`, `.rgba8Unorm`, and `.rgba8Unorm_srgb`; other formats throw
`MetalSnapshotError.readbackFailed`. Resource or blit failures also throw
`MetalSnapshotError.readbackFailed`, while command-buffer allocation failure throws
`MetalSnapshotError.commandBufferFailed`.

Defined in `Sources/ThreeSnapshotTesting/MetalOffscreenTarget.swift` and module `ThreeSnapshotTesting`.

