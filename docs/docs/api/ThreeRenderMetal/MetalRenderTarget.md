---
title: "MetalRenderTarget"
sidebar_label: "MetalRenderTarget"
description: "An offscreen color and optional depth texture pair that MetalRenderer can draw into."
---

```swift title="Declaration"
public final class MetalRenderTarget
```

An offscreen color and optional depth texture pair that `MetalRenderer` can draw into.

A render target owns a fixed-size color texture and, unless `depthFormat` is `.invalid`, a
depth texture. Select it with `MetalRenderer.setRenderTarget(_:)`, render or clear, then
switch back to the canvas with `nil`. Read pixels with
`MetalRenderer.readRenderTargetPixels(_:)`.

When `sampleCount` is greater than `1`, the target renders into multisample color and depth
textures and resolves the color attachment into a single-sample texture at the end of each
render pass. `texture` samples the resolved color texture and readback reads it as well.

```js
const renderTarget = new THREE.WebGLRenderTarget( 256, 256, { samples: 4 } );
renderer.setRenderTarget( renderTarget );
renderer.render( scene, camera );
renderer.setRenderTarget( null );
```

```swift
let renderTarget = try MetalRenderTarget(width: 256, height: 256, sampleCount: 4)
renderer.setRenderTarget(renderTarget)
renderer.render(scene, camera)
renderer.setRenderTarget(nil)
```

## Initializers

### init

```swift title="Declaration"
public convenience init(
    width: Int,
    height: Int,
    pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
    depthFormat: MTLPixelFormat = .depth32Float,
    generateMipmaps: Bool = false,
    sampleCount: Int = 1,
) throws(MetalRenderError)
```

Creates a render target using the system default Metal device.

- Parameters:
  - width: The color attachment width in pixels; must be positive.
  - height: The color attachment height in pixels; must be positive.
  - pixelFormat: The color attachment pixel format. Supports `.bgra8Unorm_srgb`,
    `.bgra8Unorm`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and `.rgba16Float`.
  - depthFormat: The depth attachment pixel format, or `.invalid` for no depth buffer.
    Supports `.depth32Float`, `.depth16Unorm`, `.depth32Float_stencil8`, and `.invalid`.
  - generateMipmaps: Whether the renderer generates mipmaps for the color texture after
    each pass. Defaults to `false`.
  - sampleCount: The number of MSAA samples per pixel. Supports `1` (no MSAA), `2`, `4`,
    and `8` when the Metal device supports that sample count. Defaults to `1`.
- Throws: `MetalRenderError.noDevice` when no Metal device is available,
  `MetalRenderError.invalidRenderTarget` for non-positive dimensions, unsupported
  formats, or an unsupported sample count, and `MetalRenderError.textureCreation` when
  texture allocation fails.

```js
const renderTarget = new THREE.WebGLRenderTarget( 512, 512, { depthBuffer: true, samples: 4 } );
```

```swift
let renderTarget = try MetalRenderTarget(
    width: 512,
    height: 512,
    depthFormat: .depth32Float,
    sampleCount: 4
)
```

## Properties

### width

```swift title="Declaration"
public let width: Int
```

The width of the render target in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the render target in pixels.

### pixelFormat

```swift title="Declaration"
public let pixelFormat: MTLPixelFormat
```

The pixel format of the color attachment.

### depthFormat

```swift title="Declaration"
public let depthFormat: MTLPixelFormat
```

The pixel format of the depth attachment, or `.invalid` when the target has no depth buffer.

### generateMipmaps

```swift title="Declaration"
public let generateMipmaps: Bool
```

Whether the renderer generates mipmaps for the color texture after each pass.

### sampleCount

```swift title="Declaration"
public let sampleCount: Int
```

The number of multisample samples per pixel. Values greater than `1` enable multisample
antialiasing with a resolve into the sampled color texture.

### depthTextureView

```swift title="Declaration"
public let depthTextureView: Texture?
```

A depth texture wrapper that samples the depth attachment after rendering.

### texture

```swift title="Declaration"
public let texture: Texture
```

A texture wrapper that samples the color attachment after the target has been rendered.

Register the target with `MetalRenderer.setRenderTarget(_:)` before assigning this
texture to `Material.map`. The color attachment is sampled in place, so its contents
reflect the latest render into the target. For multisampled targets the resolved
single-sample color texture is sampled. Use an sRGB target pixel format for
color-correct sampling; non-sRGB formats hold display-encoded values that the sampler
returns as stored.

```js
material.map = renderTarget.texture;
```

```swift
material.map = renderTarget.texture
```

## Methods

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the color and depth textures owned by this render target.

Rendering into or reading back from a disposed target fails; the renderer skips the pass
and readback throws `MetalRenderError.readbackFailed`.

```js
renderTarget.dispose();
```

```swift
renderTarget.dispose()
```

### readbackRGBA8Async

```swift title="Declaration"
public func readbackRGBA8Async(using commandQueue: any MTLCommandQueue) async throws -> [UInt8]
```

Asynchronously reads the render target into tightly packed RGBA8 pixel bytes.

Defined in `Sources/ThreeRenderMetal/Core/MetalRenderTarget.swift` and module `ThreeRenderMetal`.

