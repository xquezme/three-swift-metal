---
title: "NodeViewportFramebufferProvider"
sidebar_label: "NodeViewportFramebufferProvider"
description: "The viewport framebuffer surface used by viewport texture nodes."
---

```swift title="Declaration"
public protocol NodeViewportFramebufferProvider: AnyObject
```

The viewport framebuffer surface used by viewport texture nodes.

`MetalRenderer` conforms to this protocol in `ThreeRenderMetal`. The protocol lives in
`ThreeNodes` so lower modules can request the active target, size, and framebuffer copy
without importing the renderer module.

## Methods

### getRenderTarget

```swift title="Declaration"
func getRenderTarget() -> AnyObject?
```

Returns the active offscreen render target, or `nil` when drawing into the canvas.

### getCanvasTarget

```swift title="Declaration"
func getCanvasTarget() -> AnyObject?
```

Returns the canvas target for the active drawing surface.

### getDrawingBufferSize

```swift title="Declaration"
func getDrawingBufferSize() -> (width: Int, height: Int)
```

Returns the active drawing buffer size in pixels.

### copyFramebufferToTexture

```swift title="Declaration"
func copyFramebufferToTexture(_ texture: Texture)
```

Copies the active framebuffer into the given texture.

### getRenderTarget (2)

```swift title="Declaration"
public func getRenderTarget() -> AnyObject?
```

### getCanvasTarget (2)

```swift title="Declaration"
public func getCanvasTarget() -> AnyObject?
```

### getDrawingBufferSize (2)

```swift title="Declaration"
public func getDrawingBufferSize() -> (width: Int, height: Int)
```

### copyFramebufferToTexture (2)

```swift title="Declaration"
public func copyFramebufferToTexture(_ texture: Texture)
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

