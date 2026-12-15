---
title: "InspectorBase"
sidebar_label: "InspectorBase"
description: "Base class for inspectors that receive renderer frame callbacks."
---

```swift title="Declaration"
open class InspectorBase: EventDispatcher
```

Base class for inspectors that receive renderer frame callbacks.

```js
class InspectorBase extends EventDispatcher {}
```

```swift
let inspector = InspectorBase()
inspector.setRenderer(renderer)
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

Creates an inspector base.

## Properties

### currentFrame

```swift title="Declaration"
public var currentFrame: InspectorFrame?
```

The current frame being processed.

### isRunning

```swift title="Declaration"
public var isRunning: Bool = false
```

Whether the inspector is running.

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether the inspector accepts callbacks.

### nodeFrame

```swift title="Declaration"
public var nodeFrame: InspectorNodeFrame
```

The node frame for the current renderer.

## Methods

### setRenderer

```swift title="Declaration"
open func setRenderer(_ renderer: InspectorRendererSource?) -> Self
```

Sets the renderer for this inspector.

### getRenderer

```swift title="Declaration"
open func getRenderer() -> InspectorRendererSource?
```

Returns the renderer associated with this inspector.

### begin

```swift title="Declaration"
open func begin()
```

Called when a frame begins.

### finish

```swift title="Declaration"
open func finish()
```

Called when a frame ends.

### inspect

```swift title="Declaration"
open func inspect(_ node: Any)
```

Inspects a node for the current frame.

### computeAsync

```swift title="Declaration"
open func computeAsync(computeNode: AnyObject, dispatchSize: Any)
```

Called when a compute operation is performed.

### beginCompute

```swift title="Declaration"
open func beginCompute(uid: String, computeNode: AnyObject? = nil)
```

Called when a compute operation begins.

### finishCompute

```swift title="Declaration"
open func finishCompute(uid: String = "")
```

Called when a compute operation ends.

### beginRender

```swift title="Declaration"
open func beginRender(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?)
```

Called when a render operation begins.

### finishRender

```swift title="Declaration"
open func finishRender(uid: String = "")
```

Called when a render operation ends.

### copyTextureToTexture

```swift title="Declaration"
open func copyTextureToTexture(_ srcTexture: AnyObject?, _ dstTexture: AnyObject?)
```

Called when a texture is copied.

### copyFramebufferToTexture

```swift title="Declaration"
open func copyFramebufferToTexture(_ framebufferTexture: AnyObject?)
```

Called when a framebuffer is copied.

### dispose

```swift title="Declaration"
open func dispose()
```

Releases inspector resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

