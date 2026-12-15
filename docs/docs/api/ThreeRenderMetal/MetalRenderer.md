---
title: "MetalRenderer"
sidebar_label: "MetalRenderer"
description: "A Metal-backed renderer exposing the Three.js WebGLRenderer options and frame entry points."
---

```swift title="Declaration"
public final class MetalRenderer
```

A Metal-backed renderer exposing the Three.js `WebGLRenderer` options and frame entry points.

```js
const renderer = new THREE.WebGLRenderer( { antialias: true } );
renderer.setSize( window.innerWidth, window.innerHeight );
renderer.setClearColor( 0x000000, 0 );
renderer.clear();
```

```swift
let renderer = try MetalRenderer(offscreenWidth: 512, offscreenHeight: 512)
renderer.setSize(width: 512, height: 512)
renderer.setClearColor(Color(0x000000), alpha: 0)
renderer.clear()
```

## Nested Types

### PowerPreference

```swift title="Declaration"
public enum PowerPreference: String, Sendable, CaseIterable
```

Power preference hint mirroring the `WebGLRenderer` option. Metal does not switch GPUs
based on this value, but the option is preserved for API compatibility.

#### Enumeration Cases

##### default

```swift title="Declaration"
case `default` = "default"
/// A hint to prefer a discrete or high-performance GPU.
```

The default GPU selection.

##### highPerformance

```swift title="Declaration"
case highPerformance = "high-performance"
/// A hint to prefer an integrated or low-power GPU.
```

##### lowPower

```swift title="Declaration"
case lowPower = "low-power"
}
```

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

Renderer configuration mirroring the `WebGLRenderer` constructor parameters.

```js
const renderer = new THREE.WebGLRenderer( { antialias: true, alpha: true, reversedDepthBuffer: true } );
```

```swift
let parameters = MetalRenderer.Parameters(antialias: true, alpha: true, reversedDepthBuffer: true)
```

#### Properties

##### antialias

```swift title="Declaration"
public var antialias: Bool
```

Whether to enable multisample antialiasing.

##### alpha

```swift title="Declaration"
public var alpha: Bool
```

Whether the drawing buffer includes an alpha channel.

##### depth

```swift title="Declaration"
public var depth: Bool
```

Whether the drawing buffer has a depth buffer.

##### stencil

```swift title="Declaration"
public var stencil: Bool
```

Whether the drawing buffer has a stencil buffer.

##### premultipliedAlpha

```swift title="Declaration"
public var premultipliedAlpha: Bool
```

Whether colors are assumed to have premultiplied alpha.

##### preserveDrawingBuffer

```swift title="Declaration"
public var preserveDrawingBuffer: Bool
```

Whether to preserve the drawing buffer until it is cleared or overwritten.

##### powerPreference

```swift title="Declaration"
public var powerPreference: PowerPreference
```

A hint describing the preferred GPU configuration.

##### failIfMajorPerformanceCaveat

```swift title="Declaration"
public var failIfMajorPerformanceCaveat: Bool
```

Whether renderer creation should fail on a major performance caveat.

##### reversedDepthBuffer

```swift title="Declaration"
public var reversedDepthBuffer: Bool
```

Whether depth values use a reversed depth range.

##### shadowMapEnabled

```swift title="Declaration"
public var shadowMapEnabled: Bool
```

Whether shadow maps are enabled when the renderer is created.

## Initializers

### init

```swift title="Declaration"
public init(canvas: MetalCanvas, parameters: Parameters = Parameters()) throws
```

Creates a renderer for an existing canvas.

- Parameters:
  - canvas: The canvas that owns the render target or drawable.
  - parameters: Renderer options mirroring `WebGLRenderer`.

### init (2)

```swift title="Declaration"
public convenience init(
    offscreenWidth: Int,
    offscreenHeight: Int,
    pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
    parameters: Parameters = Parameters(),
) throws
```

Creates a renderer with an offscreen canvas of the given pixel dimensions.

- Parameters:
  - offscreenWidth: The offscreen render target width in pixels.
  - offscreenHeight: The offscreen render target height in pixels.
  - pixelFormat: The color attachment pixel format. Defaults to `.bgra8Unorm_srgb`.
  - parameters: Renderer options mirroring `WebGLRenderer`.

## Properties

### canvas

```swift title="Declaration"
public let canvas: MetalCanvas
```

The canvas this renderer draws into.

### parameters

```swift title="Declaration"
public let parameters: Parameters
```

The parameters used to create the renderer.

### shadowMap

```swift title="Declaration"
public var shadowMap: ShadowMapConfig
```

The shadow map settings for subsequent renders, mirroring `renderer.shadowMap`.

Shadows are disabled by default and are initialized from `parameters.shadowMapEnabled`.
Directional, point, and spot lights with `castShadow` contribute depth maps for meshes
with `castShadow`, and lit meshes with `receiveShadow` sample them.

```js
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFShadowMap;
```

```swift
renderer.shadowMap.enabled = true
renderer.shadowMap.type = .pcf
```

### autoClear

```swift title="Declaration"
public var autoClear = true
```

The current clear color in linear working color space.
Whether rendering clears the active attachments.

### autoClearColor

```swift title="Declaration"
public var autoClearColor = true
```

Whether automatic clearing includes the color target.

### autoClearDepth

```swift title="Declaration"
public var autoClearDepth = true
```

Whether automatic clearing includes the depth target.

### autoClearStencil

```swift title="Declaration"
public var autoClearStencil = true
```

Whether automatic clearing includes the stencil target.

### clearColor

```swift title="Declaration"
public private(set) var clearColor: Color
```

### clearAlpha

```swift title="Declaration"
public private(set) var clearAlpha: CGFloat
```

The current clear alpha in the range `0...1`.

### toneMapping

```swift title="Declaration"
public var toneMapping: ToneMapping = .noToneMapping
```

The tone mapping operator applied to rendered materials.

Defaults to `NoToneMapping` so linear output is unchanged unless an operator is selected.
Materials with `toneMapped = false` skip the operator.

```js
renderer.toneMapping = THREE.ACESFilmicToneMapping;
```

```swift
renderer.toneMapping = ACESFilmicToneMapping
```

### toneMappingExposure

```swift title="Declaration"
public var toneMappingExposure: CGFloat = 1
```

The exposure multiplier applied before tone mapping.

Changing this value takes effect on the next render without rebuilding shader pipelines.

```js
renderer.toneMappingExposure = 1.5;
```

```swift
renderer.toneMappingExposure = 1.5
```

### renderTarget

```swift title="Declaration"
public private(set) var renderTarget: MetalRenderTarget?
```

The offscreen target that `render(_:_:)` and `clear()` draw into, or `nil` when drawing
into the canvas.

```js
const renderTarget = new THREE.WebGLRenderTarget( 128, 128 );
renderer.setRenderTarget( renderTarget );
const activeTarget = renderer.getRenderTarget();
```

```swift
let renderTarget = try MetalRenderTarget(width: 128, height: 128)
renderer.setRenderTarget(renderTarget)
let activeTarget = renderer.renderTarget
```

### device

```swift title="Declaration"
public var device: any MTLDevice
```

The Metal device backing this renderer.

### commandQueue

```swift title="Declaration"
public var commandQueue: any MTLCommandQueue
```

The Metal command queue used by this renderer.

### deviceCapabilities

```swift title="Declaration"
public var deviceCapabilities: MetalDeviceCapabilities
```

The capabilities of the Metal device backing this renderer.

### isCapturing

```swift title="Declaration"
public var isCapturing: Bool
```

Whether a Metal GPU frame capture is currently active.

### scheduledComputeNodes

```swift title="Declaration"
public var scheduledComputeNodes: [ComputeNode]
```

The compute nodes dispatched automatically during each render frame.

The renderer dispatches each scheduled node once per `render(_:_:)` call, before the
scene draw. Adding the same node more than once has no effect.

```js
const kernel = Fn( () => {
    storageBuffer.element( instanceIndex ).assign( instanceIndex );
} )().compute( 64 );
// ComputeNode.updateBefore() dispatches the kernel during the render frame.
```

```swift
let kernel = Fn("writeIndices", returnType: "void") { _, builder in
    _ = builder.build(storageBuffer.element(instanceIndex).assign(instanceIndex), "void")
    return ConstNode(0, nodeType: "void")
}.compute(64)
renderer.scheduledComputeNodes = [kernel]
```

### lastComputeError

```swift title="Declaration"
public var lastComputeError: (any Error)?
```

The error from the most recent failing compute dispatch.

Explicit `compute(_:)` and `computeAsync(_:)` calls throw the same error.
Automatic render-frame dispatches record the error here and continue rendering.

```js
renderer.compute( kernel );
```

```swift
try? renderer.compute(kernel)
let error = renderer.lastComputeError
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

Resizes the canvas drawable to the given pixel dimensions.

### setClearColor

```swift title="Declaration"
public func setClearColor(_ color: Color, alpha: CGFloat = 1)
```

Sets the clear color and alpha.

### setClearAlpha

```swift title="Declaration"
public func setClearAlpha(_ alpha: CGFloat)
```

Sets the clear alpha.

### getClearColor

```swift title="Declaration"
public func getClearColor() -> Color
```

Returns the current clear color.

### getClearAlpha

```swift title="Declaration"
public func getClearAlpha() -> CGFloat
```

Returns the current clear alpha.

### setRenderTarget

```swift title="Declaration"
public func setRenderTarget(_ target: MetalRenderTarget?)
```

Sets the offscreen render target that subsequent `render(_:_:)` and `clear()` calls draw
into, or `nil` to draw into the canvas again.

The renderer uses the target's color and depth pixel formats, dimensions, and textures;
switching targets or back to the canvas resets the viewport to the active attachment size.
The target must have been created with the same Metal device as the renderer's canvas.

```js
const renderTarget = new THREE.WebGLRenderTarget( 128, 128 );
renderer.setRenderTarget( renderTarget );
renderer.render( scene, camera );
renderer.setRenderTarget( null );
```

```swift
let renderTarget = try MetalRenderTarget(width: 128, height: 128)
renderer.setRenderTarget(renderTarget)
renderer.render(scene, camera)
renderer.setRenderTarget(nil)
```

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> AnyObject?
```

Returns the active offscreen render target as an opaque reference.

Viewport texture nodes use this method through `NodeViewportFramebufferProvider`.

### getCanvasTarget

```swift title="Declaration"
public func getCanvasTarget() -> AnyObject?
```

Returns the canvas target for the active drawing surface.

Viewport texture nodes use this method through `NodeViewportFramebufferProvider`.

### getDrawingBufferSize

```swift title="Declaration"
public func getDrawingBufferSize() -> (width: Int, height: Int)
```

Returns the active drawing buffer size in pixels.

The size is the active render target size, or the canvas drawable size when no render
target is selected.

### getDrawingBufferSize (2)

```swift title="Declaration"
public func getDrawingBufferSize(_ target: inout Vector2) -> Vector2
```

Returns the active drawing buffer size in the given vector.

### copyFramebufferToTexture

```swift title="Declaration"
public func copyFramebufferToTexture(_ texture: Texture)
```

Copies the active framebuffer into a framebuffer texture.

The copy uses the active render target or the offscreen canvas color attachment. For a
depth texture, the copy uses the active depth attachment. The destination texture must
have non-zero image dimensions; viewport texture nodes resize the texture before copying.

```js
renderer.copyFramebufferToTexture( framebufferTexture );
```

```swift
renderer.copyFramebufferToTexture(framebufferTexture)
```

### copyFramebufferToTexture (2)

```swift title="Declaration"
public func copyFramebufferToTexture(_ texture: Texture, position: Vector2?, level: Int)
```

Copies a region of the active framebuffer into a framebuffer texture.

### clear

```swift title="Declaration"
public func clear(color: Bool = true, depth: Bool = true, stencil: Bool = true)
```

Clears the active color, depth, and stencil targets as requested.

When a render target is selected, its color attachment and, when present, its depth
attachment are cleared. Otherwise the canvas drawable is cleared.

- Parameters:
  - color: Whether to clear the color target.
  - depth: Whether to clear the depth target.
  - stencil: Whether to clear the stencil target.

### setColorWrite

```swift title="Declaration"
public func setColorWrite(_ enabled: Bool)
```

Enables or disables color writes for subsequent draws and clears.

### setDepthWrite

```swift title="Declaration"
public func setDepthWrite(_ enabled: Bool)
```

Enables or disables depth writes for subsequent draws and clears.

### setStencilTest

```swift title="Declaration"
public func setStencilTest(_ enabled: Bool)
```

Enables or disables the global stencil test.

### setStencilFunc

```swift title="Declaration"
public func setStencilFunc(_ function: StencilFunc, reference: Int = 0, mask: Int = 0xff)
```

Sets the global stencil comparison function, reference value, and read mask.

### setStencilWriteMask

```swift title="Declaration"
public func setStencilWriteMask(_ mask: Int)
```

Sets the global stencil write mask.

### setStencilOp

```swift title="Declaration"
public func setStencilOp(fail: StencilOp, zFail: StencilOp, zPass: StencilOp)
```

Sets the global stencil operations for failed, depth-failed, and passing tests.

### setStencilClear

```swift title="Declaration"
public func setStencilClear(_ value: Int)
```

Sets the value used to clear the stencil buffer.

### setStencilLocked

```swift title="Declaration"
public func setStencilLocked(_ locked: Bool)
```

Locks or unlocks the stencil state so automatic clears preserve the mask.

### render

```swift title="Declaration"
public func render(_ scene: Scene, _ camera: Camera)
```

Renders a scene from a camera into the active render target, or into the canvas when no
render target is selected.

Updates scene world matrices, camera world and projection matrices, collects visible
`Mesh`, `Line`, `LineSegments`, `LineLoop`, `Points`, and `Sprite` objects with single
supported materials into sorted opaque and transparent lists, and draws them with depth
testing.

Meshes use `MeshBasicMaterial`, `MeshLambertMaterial`, `MeshPhongMaterial`,
`MeshStandardMaterial`, or `MeshPhysicalMaterial`, as well as `ShaderMaterial` and
`RawShaderMaterial`. Lines use `LineBasicMaterial` with one-pixel Metal line primitives,
so `linewidth`, `linecap`, and `linejoin` have no effect; `LineDashedMaterial` is skipped
until the dashed shader is implemented. Points use `PointsMaterial` point sprites with `size`,
perspective `sizeAttenuation`, optional vertex colors, and point-coordinate map sampling.
Sprites use `SpriteMaterial` camera-facing billboards with `center`, `rotation`, world
scale, optional `sizeAttenuation`, vertex-free quad generation, and map sampling. Visible
ambient, hemisphere, directional, point, and spot lights (up to four of each type) are
packed into fixed view-space uniforms for lit materials, and scene fog is applied when the
material enables it. When `shadowMap.enabled` is true, lights with `castShadow` render
offscreen depth-only shadow maps (directional orthographic, spot perspective, and point
cube faces up to four lights of each type), and lit meshes with `receiveShadow` use the
`Basic`, `PCF`, or `PCFSoft` shadow sampling configured by `shadowMap.type`.
`ShaderMaterial` and `RawShaderMaterial` GLSL is translated to Metal
Shading Language with built-in declarations, per-stage uniform buffers, and `sampler2D`
texture bindings; a mesh whose shader fails translation or pipeline creation is skipped
with a diagnostic for that frame. When `toneMapping` is not `NoToneMapping`, materials
with `toneMapped = true` apply the selected operator scaled by `toneMappingExposure`
before output color-space encoding. A `Color` scene background overrides the renderer clear
color. Other object and material types, multi-material arrays, `LineDashedMaterial`,
point and sprite `alphaMap` textures, sprite vertex colors, and point geometry UV mapping
are skipped.

```js
renderer.render( scene, camera );
```

```swift
renderer.render(scene, camera)
```

- Parameters:
  - scene: The scene to traverse and render.
  - camera: The camera providing view and projection matrices.

### readRenderTargetPixels

```swift title="Declaration"
public func readRenderTargetPixels(_ target: MetalRenderTarget? = nil) throws -> MetalReadback
```

Reads a render target back into RGBA8 pixel bytes.

Reads `target` when supplied, otherwise the active render target. Throws
`MetalRenderError.readbackFailed` when no target is supplied or active, when the target
has been disposed, or when its pixel format is not readable. Supported formats are
`.bgra8Unorm`, `.bgra8Unorm_srgb`, `.rgba8Unorm`, `.rgba8Unorm_srgb`, and `.rgba16Float`.

```js
const renderTarget = new THREE.WebGLRenderTarget( 64, 64 );
renderer.setRenderTarget( renderTarget );
renderer.clear();
const pixels = new Uint8Array( 64 * 64 * 4 );
renderer.readRenderTargetPixels( renderTarget, 0, 0, 64, 64, pixels );
```

```swift
let renderTarget = try MetalRenderTarget(width: 64, height: 64)
renderer.setRenderTarget(renderTarget)
renderer.clear()
let readback = try renderer.readRenderTargetPixels(renderTarget)
```

### readPixels

```swift title="Declaration"
public func readPixels() async throws -> MetalReadback
```

Reads the offscreen canvas back into RGBA8 pixel bytes.

Throws `MetalRenderError.readbackFailed` when the canvas is not an `OffscreenMetalCanvas`.

### readRenderTargetPixelsAsync

```swift title="Declaration"
public func readRenderTargetPixelsAsync(_ target: MetalRenderTarget? = nil) async throws -> MetalReadback
```

Asynchronously reads a render target back into RGBA8 pixel bytes.

### startCapture

```swift title="Declaration"
public func startCapture(
    destination: MetalFrameCapture.Destination = .gpuTrace,
    outputURL: URL? = nil,
) throws
```

Starts a Metal GPU frame capture for this renderer's device.

### stopCapture

```swift title="Declaration"
public func stopCapture()
```

Stops an active Metal GPU frame capture.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases cached pipelines and buffers owned by the renderer.

### addComputeNode

```swift title="Declaration"
public func addComputeNode(_ computeNode: ComputeNode)
```

Adds a compute node to the automatic render-frame dispatch queue.

The renderer dispatches the node once per render call until it is removed.

```js
const kernel = Fn( () => { /* body */ } )().compute( 64 );
renderer.compute( kernel );
```

```swift
let kernel = Fn("update", returnType: "void") { _, builder in
    return ConstNode(0, nodeType: "void")
}.compute(64)
renderer.addComputeNode(kernel)
```

- Parameter computeNode: The compute node to dispatch each render frame.

### removeComputeNode

```swift title="Declaration"
public func removeComputeNode(_ computeNode: ComputeNode)
```

Removes a compute node from the automatic render-frame dispatch queue.

```js
// Stop dispatching the kernel during render frames.
```

```swift
renderer.removeComputeNode(kernel)
```

- Parameter computeNode: The compute node to remove.

### removeAllComputeNodes

```swift title="Declaration"
public func removeAllComputeNodes()
```

Removes every compute node from the automatic render-frame dispatch queue.

```js
// Stop dispatching all kernels during render frames.
```

```swift
renderer.removeAllComputeNodes()
```

### compute

```swift title="Declaration"
public func compute(_ computeNode: ComputeNode) throws
```

Compiles and runs a TSL compute node on the Metal GPU.

The dispatch updates the storage buffers and storage textures attached to the node.
This synchronous entry point is intended for tools and tests.

### computeAsync

```swift title="Declaration"
public func computeAsync(_ computeNode: ComputeNode) async throws
```

Compiles and runs a TSL compute node on the Metal GPU without blocking the main actor.

The dispatch updates the storage buffers and storage textures attached to the node.

Defined in `Sources/ThreeRenderMetal/Core/MetalRenderer.swift` and module `ThreeRenderMetal`.

