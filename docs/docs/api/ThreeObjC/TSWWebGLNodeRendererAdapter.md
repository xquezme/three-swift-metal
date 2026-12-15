---
title: "TSWWebGLNodeRendererAdapter"
sidebar_label: "TSWWebGLNodeRendererAdapter"
description: "Public class TSWWebGLNodeRendererAdapter in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeRendererAdapter: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(rendererObject: AnyObject?)
```

### init (3)

```swift title="Declaration"
public init(
    rendererObject: AnyObject?,
    toneMappingKey: String?,
    outputColorSpaceKey: String?,
    toneMappingExposure: NSNumber?,
    shadowMapEnabled: NSNumber?,
)
```

## Properties

### rendererObject

```swift title="Declaration"
@objc public var rendererObject: AnyObject?
```

### renderFrame

```swift title="Declaration"
@objc public var renderFrame: Int
```

### toneMappingKey

```swift title="Declaration"
@objc public var toneMappingKey: String
```

### outputColorSpaceKey

```swift title="Declaration"
@objc public var outputColorSpaceKey: String
```

### toneMappingExposure

```swift title="Declaration"
@objc public var toneMappingExposure: CGFloat
```

### supportsTextureCompare

```swift title="Declaration"
@objc public var supportsTextureCompare: Bool
```

### shadowMapEnabled

```swift title="Declaration"
@objc public var shadowMapEnabled: Bool
```

### cacheKey

```swift title="Declaration"
@objc public var cacheKey: String
```

### nodesRenderer

```swift title="Declaration"
@objc public var nodesRenderer: TSWWebGLNodesRenderer
```

## Methods

### beginRender

```swift title="Declaration"
@objc(beginRender:) public func beginRender(_ scene: TSWObject3D?)
```

### finishRender

```swift title="Declaration"
@objc(finishRender:) public func finishRender(_ scene: TSWObject3D?)
```

### advanceRenderFrame

```swift title="Declaration"
@objc public func advanceRenderFrame()
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

