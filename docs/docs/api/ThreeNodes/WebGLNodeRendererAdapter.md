---
title: "WebGLNodeRendererAdapter"
sidebar_label: "WebGLNodeRendererAdapter"
description: "A native renderer adapter used by WebGLNodesHandler."
---

```swift title="Declaration"
public final class WebGLNodeRendererAdapter: WebGLNodesRenderer
```

A native renderer adapter used by `WebGLNodesHandler`.

The adapter accepts a conforming renderer or extracts `toneMapping`, `toneMappingExposure`,
and `shadowMap.enabled` from a renderer object such as `MetalRenderer`.

```js
const handler = new WebGLNodesHandler();
handler.setRenderer( renderer );
```

```swift
let handler = WebGLNodesHandler()
handler.setRenderer(renderer)
```

## Initializers

### init

```swift title="Declaration"
public init(
    rendererObject: AnyObject?,
    toneMappingKey: String? = nil,
    outputColorSpaceKey: String? = nil,
    toneMappingExposure: CGFloat? = nil,
    shadowMapEnabled: Bool? = nil,
)
```

Creates an adapter around a renderer object.

## Properties

### rendererObject

```swift title="Declaration"
public let rendererObject: AnyObject?
```

The adapted renderer object.

### renderFrame

```swift title="Declaration"
public private(set) var renderFrame = 0
```

The number of frame increments requested by node materials.

### toneMappingKey

```swift title="Declaration"
public var toneMappingKey: String
```

### outputColorSpaceKey

```swift title="Declaration"
public var outputColorSpaceKey: String
```

### toneMappingExposure

```swift title="Declaration"
public var toneMappingExposure: CGFloat
```

### supportsTextureCompare

```swift title="Declaration"
public var supportsTextureCompare: Bool
```

### shadowMapEnabled

```swift title="Declaration"
public var shadowMapEnabled: Bool
```

### cacheKey

```swift title="Declaration"
public var cacheKey: String
```

## Methods

### beginRender

```swift title="Declaration"
public func beginRender(_ scene: Object3D?)
```

### finishRender

```swift title="Declaration"
public func finishRender(_ scene: Object3D?)
```

### advanceRenderFrame

```swift title="Declaration"
public func advanceRenderFrame()
```

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> AnyObject?
```

### getCanvasTarget

```swift title="Declaration"
public func getCanvasTarget() -> AnyObject?
```

### getDrawingBufferSize

```swift title="Declaration"
public func getDrawingBufferSize() -> (width: Int, height: Int)
```

### copyFramebufferToTexture

```swift title="Declaration"
public func copyFramebufferToTexture(_ texture: Texture)
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

