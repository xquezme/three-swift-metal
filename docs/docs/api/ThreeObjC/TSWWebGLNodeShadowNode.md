---
title: "TSWWebGLNodeShadowNode"
sidebar_label: "TSWWebGLNodeShadowNode"
description: "Public class TSWWebGLNodeShadowNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeShadowNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(light: TSWObject3D?)
```

### init (2)

```swift title="Declaration"
@objc public override init()
```

## Properties

### isShadowNode

```swift title="Declaration"
@objc public var isShadowNode: Bool
```

### shadowMap

```swift title="Declaration"
@objc public var shadowMap: TSWRenderTarget?
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWRenderTargetTexture?
```

### bias

```swift title="Declaration"
@objc public var bias: CGFloat
```

### normalBias

```swift title="Declaration"
@objc public var normalBias: CGFloat
```

### radius

```swift title="Declaration"
@objc public var radius: CGFloat
```

### intensity

```swift title="Declaration"
@objc public var intensity: CGFloat
```

### isRendererManaged

```swift title="Declaration"
@objc public var isRendererManaged: Bool
```

### light

```swift title="Declaration"
@objc public var light: TSWObject3D?
```

## Methods

### setupRenderTarget

```swift title="Declaration"
public func setupRenderTarget(shadowMap: TSWRenderTarget?, depthTexture: TSWRenderTargetTexture?)
```

### setupRenderTarget (2)

```swift title="Declaration"
public func setupRenderTarget(shadow: AnyObject)
```

### makeRendererManaged

```swift title="Declaration"
@objc public func makeRendererManaged()
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

