---
title: "WebGLNodesRenderer"
sidebar_label: "WebGLNodesRenderer"
description: "The renderer surface used by WebGLNodesHandler."
---

```swift title="Declaration"
public protocol WebGLNodesRenderer: NodeViewportFramebufferProvider
```

The renderer surface used by `WebGLNodesHandler`.

`MetalRenderer` does not conform to this protocol directly because ThreeNodes is a lower
module in the package graph. `setRenderer(_:)` adapts any renderer object through this
protocol or through reflected renderer state.

```js
const key = renderer.toneMapping + renderer.outputColorSpace;
```

```swift
let key = renderer.toneMappingKey + renderer.outputColorSpaceKey
```

## Properties

### toneMappingKey

```swift title="Declaration"
var toneMappingKey: String
```

The active tone mapping operator name.

### outputColorSpaceKey

```swift title="Declaration"
var outputColorSpaceKey: String
```

The active output color space name.

### toneMappingExposure

```swift title="Declaration"
var toneMappingExposure: CGFloat
```

The exposure multiplier applied before tone mapping.

### supportsTextureCompare

```swift title="Declaration"
var supportsTextureCompare: Bool
```

Whether depth texture comparison is available.

### shadowMapEnabled

```swift title="Declaration"
var shadowMapEnabled: Bool
```

Whether the renderer runs a shadow map pass.

### cacheKey

```swift title="Declaration"
var cacheKey: String
```

A stable renderer program cache key.

### toneMappingKey (2)

```swift title="Declaration"
public var toneMappingKey: String
```

### outputColorSpaceKey (2)

```swift title="Declaration"
public var outputColorSpaceKey: String
```

### toneMappingExposure (2)

```swift title="Declaration"
public var toneMappingExposure: CGFloat
```

### supportsTextureCompare (2)

```swift title="Declaration"
public var supportsTextureCompare: Bool
```

### shadowMapEnabled (2)

```swift title="Declaration"
public var shadowMapEnabled: Bool
```

### cacheKey (2)

```swift title="Declaration"
public var cacheKey: String
```

## Methods

### beginRender

```swift title="Declaration"
func beginRender(_ scene: Object3D?)
```

Starts a render pass for a scene.

### finishRender

```swift title="Declaration"
func finishRender(_ scene: Object3D?)
```

Ends a render pass for a scene.

### advanceRenderFrame

```swift title="Declaration"
func advanceRenderFrame()
```

Advances the renderer render frame counter.

### beginRender (2)

```swift title="Declaration"
public func beginRender(_ scene: Object3D?)
```

### finishRender (2)

```swift title="Declaration"
public func finishRender(_ scene: Object3D?)
```

### advanceRenderFrame (2)

```swift title="Declaration"
public func advanceRenderFrame()
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

