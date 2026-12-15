---
title: "TSWWebGLRenderTarget"
sidebar_label: "TSWWebGLRenderTarget"
description: "Public class TSWWebGLRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLRenderTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(width: Int, height: Int, depth: Int)
```

## Properties

### isRenderTarget

```swift title="Declaration"
@objc public var isRenderTarget: Bool
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### depth

```swift title="Declaration"
@objc public var depth: Int
```

### depthBuffer

```swift title="Declaration"
@objc public var depthBuffer: Bool
```

### stencilBuffer

```swift title="Declaration"
@objc public var stencilBuffer: Bool
```

### samples

```swift title="Declaration"
@objc public var samples: Int
```

### texture

```swift title="Declaration"
@objc public var texture: TSWRenderTargetTexture
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWRenderTargetTexture?
```

### scissor

```swift title="Declaration"
@objc public var scissor: TSWVector4
```

### viewport

```swift title="Declaration"
@objc public var viewport: TSWVector4
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

### setSize (2)

```swift title="Declaration"
public func setSize(width: Int, height: Int, depth: Int)
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWWebGLRenderTarget
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWWebGLRenderTarget) -> TSWWebGLRenderTarget
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

