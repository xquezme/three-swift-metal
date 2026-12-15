---
title: "TSWInspectorBase"
sidebar_label: "TSWInspectorBase"
description: "Public class TSWInspectorBase in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorBase: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### currentFrame

```swift title="Declaration"
@objc public var currentFrame: TSWInspectorFrame?
```

### isRunning

```swift title="Declaration"
@objc public var isRunning: Bool
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### nodeFrame

```swift title="Declaration"
@objc public var nodeFrame: TSWInspectorNodeFrame
```

## Methods

### setRenderer

```swift title="Declaration"
@objc(setRenderer:) @discardableResult public func setRenderer(
    _ renderer: TSWInspectorRendererSource?
) -> TSWInspectorBase
```

### getRenderer

```swift title="Declaration"
@objc(getRenderer) public func getRenderer() -> TSWInspectorRendererSource?
```

### begin

```swift title="Declaration"
@objc(begin) public func begin()
```

### finish

```swift title="Declaration"
@objc(finish) public func finish()
```

### inspect

```swift title="Declaration"
@objc(inspect:) public func inspect(_ node: Any)
```

### computeAsync

```swift title="Declaration"
@objc(computeAsyncComputeNode:dispatchSize:) public func computeAsync(computeNode: AnyObject, dispatchSize: Any)
```

### beginCompute

```swift title="Declaration"
@objc(beginComputeUid:computeNode:) public func beginCompute(uid: String, computeNode: AnyObject?)
```

### finishCompute

```swift title="Declaration"
@objc(finishComputeUid:) public func finishCompute(uid: String)
```

### beginRender

```swift title="Declaration"
@objc(beginRenderUid:scene:camera:renderTarget:) public func beginRender(
    uid: String,
    scene: TSWScene?,
    camera: TSWCamera?,
    renderTarget: TSWRenderTarget?,
)
```

### finishRender

```swift title="Declaration"
@objc(finishRenderUid:) public func finishRender(uid: String)
```

### copyTextureToTexture

```swift title="Declaration"
@objc(copyTextureToTexture:dstTexture:) public func copyTextureToTexture(
    _ srcTexture: AnyObject?,
    _ dstTexture: AnyObject?,
)
```

### copyFramebufferToTexture

```swift title="Declaration"
@objc(copyFramebufferToTexture:) public func copyFramebufferToTexture(_ framebufferTexture: AnyObject?)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

