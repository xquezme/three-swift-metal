---
title: "WebGLCubeRenderTarget"
sidebar_label: "WebGLCubeRenderTarget"
description: "A cube render target compatible with the Three.js WebGLCubeRenderTarget surface."
---

```swift title="Declaration"
public final class WebGLCubeRenderTarget
```

A cube render target compatible with the Three.js `WebGLCubeRenderTarget` surface.

On Apple platforms cube textures are rendered through `MetalCubeRenderTarget` and
`PMREMGenerator`; this type keeps the translated API and exposes its cube texture and
equirectangular conversion behavior.

```js
const cubeTarget = new THREE.WebGLCubeRenderTarget( 256 );
cubeTarget.fromEquirectangularTexture( renderer, texture );
```

```swift
let cubeTarget = WebGLCubeRenderTarget(256)
try cubeTarget.fromEquirectangularTexture(renderer: renderer, texture: texture)
```

## Initializers

### init

```swift title="Declaration"
public init(_ size: Int = 1, _ options: RenderTarget.Options = RenderTarget.Options())
```

## Properties

### width

```swift title="Declaration"
public var width: Int
```

The face size in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height in pixels.

### depth

```swift title="Declaration"
public var depth: Int = 1
```

The cube depth, always one.

### texture

```swift title="Declaration"
public var texture: CubeTexture
```

The cube texture owned by this target.

### options

```swift title="Declaration"
public let options: RenderTarget.Options
```

The render target options used to configure the cube texture.

## Methods

### fromEquirectangularTexture

```swift title="Declaration"
public func fromEquirectangularTexture(
    renderer: MetalRenderer,
    texture source: Texture,
) throws -> WebGLCubeRenderTarget
```

Converts an equirectangular texture into a prefiltered cube texture on this target.

### clear

```swift title="Declaration"
public func clear(
    renderer: MetalRenderer,
    color: Bool = true,
    depth: Bool = true,
    stencil: Bool = true,
)
```

Clears the renderer's current target.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the cube texture resources.

Defined in `Sources/ThreeRenderMetal/Core/WebGLCubeRenderTarget.swift` and module `ThreeRenderMetal`.

