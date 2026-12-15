---
title: "RenderTarget"
sidebar_label: "RenderTarget"
description: "A buffer where the GPU draws pixels for an offscreen render pass."
---

```swift title="Declaration"
public class RenderTarget: EventDispatcher
```

A buffer where the GPU draws pixels for an offscreen render pass.

```js
const renderTarget = new THREE.WebGLRenderTarget( 512, 512, { samples: 4 } );
renderTarget.setSize( 1024, 1024 );
```

```swift
let renderTarget = RenderTarget(512, 512, .init(samples: 4))
renderTarget.setSize(1024, 1024)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for a render target.

```js
const options = { depthBuffer: true, samples: 4 };
```

```swift
let options = RenderTarget.Options(depthBuffer: true, samples: 4)
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    generateMipmaps: Bool = false,
    mipmapsAutoUpdate: Bool = true,
    magFilter: TextureFilter = .linear,
    minFilter: TextureFilter = .linear,
    format: TextureFormat = .rgba,
    type: TextureDataType = .unsignedByte,
    internalFormat: String? = nil,
    wrapS: TextureWrapping = .clampToEdge,
    wrapT: TextureWrapping = .clampToEdge,
    wrapR: TextureWrapping = .clampToEdge,
    anisotropy: Int = 1,
    colorSpace: ColorSpace = NoColorSpace,
    mapping: TextureMapping = .uv,
    flipY: Bool = false,
    depthBuffer: Bool = true,
    stencilBuffer: Bool = false,
    resolveColorBuffer: Bool = true,
    resolveDepthBuffer: Bool = true,
    resolveStencilBuffer: Bool = true,
    storeMultisampledColorBuffer: Bool = true,
    storeMultisampledDepthBuffer: Bool = true,
    storeMultisampledStencilBuffer: Bool = true,
    samples: Int = 0,
    count: Int = 1,
    depth: Int = 1,
    multiview: Bool = false,
    useArrayDepthTexture: Bool = false
)
```

#### Properties

##### generateMipmaps

```swift title="Declaration"
public var generateMipmaps: Bool
```

##### mipmapsAutoUpdate

```swift title="Declaration"
public var mipmapsAutoUpdate: Bool
```

##### magFilter

```swift title="Declaration"
public var magFilter: TextureFilter
```

##### minFilter

```swift title="Declaration"
public var minFilter: TextureFilter
```

##### format

```swift title="Declaration"
public var format: TextureFormat
```

##### type

```swift title="Declaration"
public var type: TextureDataType
```

##### internalFormat

```swift title="Declaration"
public var internalFormat: String?
```

##### wrapS

```swift title="Declaration"
public var wrapS: TextureWrapping
```

##### wrapT

```swift title="Declaration"
public var wrapT: TextureWrapping
```

##### wrapR

```swift title="Declaration"
public var wrapR: TextureWrapping
```

##### anisotropy

```swift title="Declaration"
public var anisotropy: Int
```

##### colorSpace

```swift title="Declaration"
public var colorSpace: ColorSpace
```

##### mapping

```swift title="Declaration"
public var mapping: TextureMapping
```

##### flipY

```swift title="Declaration"
public var flipY: Bool
```

##### depthBuffer

```swift title="Declaration"
public var depthBuffer: Bool
```

##### stencilBuffer

```swift title="Declaration"
public var stencilBuffer: Bool
```

##### resolveColorBuffer

```swift title="Declaration"
public var resolveColorBuffer: Bool
```

##### resolveDepthBuffer

```swift title="Declaration"
public var resolveDepthBuffer: Bool
```

##### resolveStencilBuffer

```swift title="Declaration"
public var resolveStencilBuffer: Bool
```

##### storeMultisampledColorBuffer

```swift title="Declaration"
public var storeMultisampledColorBuffer: Bool
```

##### storeMultisampledDepthBuffer

```swift title="Declaration"
public var storeMultisampledDepthBuffer: Bool
```

##### storeMultisampledStencilBuffer

```swift title="Declaration"
public var storeMultisampledStencilBuffer: Bool
```

##### samples

```swift title="Declaration"
public var samples: Int
```

##### count

```swift title="Declaration"
public var count: Int
```

##### depth

```swift title="Declaration"
public var depth: Int
```

##### multiview

```swift title="Declaration"
public var multiview: Bool
```

##### useArrayDepthTexture

```swift title="Declaration"
public var useArrayDepthTexture: Bool
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Int = 1,
    _ height: Int = 1,
    _ options: Options = Options(),
    depthTexture: RenderTargetTexture? = nil
)
```

## Properties

### width

```swift title="Declaration"
public var width: Int
```

The width of the render target.

### height

```swift title="Declaration"
public var height: Int
```

The height of the render target.

### depth

```swift title="Declaration"
public var depth: Int
```

The depth of the render target.

### scissor

```swift title="Declaration"
public var scissor: Vector4
```

The viewport area that fragments outside of are discarded.

### scissorTest

```swift title="Declaration"
public var scissorTest: Bool = false
```

Whether the scissor test is enabled.

### viewport

```swift title="Declaration"
public var viewport: Vector4
```

The viewport of the render target.

### textures

```swift title="Declaration"
public var textures: [RenderTargetTexture] = []
```

The color attachment textures.

### depthBuffer

```swift title="Declaration"
public var depthBuffer: Bool
```

Whether to allocate a depth buffer.

### stencilBuffer

```swift title="Declaration"
public var stencilBuffer: Bool
```

Whether to allocate a stencil buffer.

### resolveColorBuffer

```swift title="Declaration"
public var resolveColorBuffer: Bool
```

Whether to resolve the color buffer.

### resolveDepthBuffer

```swift title="Declaration"
public var resolveDepthBuffer: Bool
```

Whether to resolve the depth buffer.

### resolveStencilBuffer

```swift title="Declaration"
public var resolveStencilBuffer: Bool
```

Whether to resolve the stencil buffer.

### storeMultisampledColorBuffer

```swift title="Declaration"
public var storeMultisampledColorBuffer: Bool
```

Whether to store the multisampled color buffer.

### storeMultisampledDepthBuffer

```swift title="Declaration"
public var storeMultisampledDepthBuffer: Bool
```

Whether to store the multisampled depth buffer.

### storeMultisampledStencilBuffer

```swift title="Declaration"
public var storeMultisampledStencilBuffer: Bool
```

Whether to store the multisampled stencil buffer.

### samples

```swift title="Declaration"
public var samples: Int
```

The number of MSAA samples.

### multiview

```swift title="Declaration"
public var multiview: Bool
```

Whether this target is used for multiview rendering.

### useArrayDepthTexture

```swift title="Declaration"
public var useArrayDepthTexture: Bool
```

Whether to create the depth texture as an array texture.

### depthTexture

```swift title="Declaration"
public var depthTexture: RenderTargetTexture?
```

An optional depth texture attachment.

### texture

```swift title="Declaration"
public var texture: RenderTargetTexture
```

The texture representing the default color attachment.

## Methods

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int, _ depth: Int = 1)
```

Sets the size of this render target.

### clone

```swift title="Declaration"
public func clone() -> RenderTarget
```

Returns a new render target with copied values from this instance.

### copy

```swift title="Declaration"
public func copy(_ source: RenderTarget) -> Self
```

Copies the settings of the given render target.

### dispose

```swift title="Declaration"
public func dispose()
```

Dispatches a `dispose` event for GPU resources associated with this target.

Defined in `Sources/ThreeCore/RenderTarget.swift` and module `ThreeCore`.

