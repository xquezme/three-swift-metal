---
title: "TSWWebGLNodesRenderer"
sidebar_label: "TSWWebGLNodesRenderer"
description: "Public class TSWWebGLNodesRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodesRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(rendererAdapter: TSWWebGLNodeRendererAdapter)
```

## Properties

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

