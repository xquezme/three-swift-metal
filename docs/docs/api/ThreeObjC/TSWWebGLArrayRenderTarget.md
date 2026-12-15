---
title: "TSWWebGLArrayRenderTarget"
sidebar_label: "TSWWebGLArrayRenderTarget"
description: "Public class TSWWebGLArrayRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLArrayRenderTarget: NSObject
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

### isWebGLArrayRenderTarget

```swift title="Declaration"
@objc public var isWebGLArrayRenderTarget: Bool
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

### texture

```swift title="Declaration"
@objc public var texture: TSWRenderTargetTexture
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
@objc public func clone() -> TSWWebGLArrayRenderTarget
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWWebGLArrayRenderTarget) -> TSWWebGLArrayRenderTarget
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

