---
title: "TSWRenderTarget3D"
sidebar_label: "TSWRenderTarget3D"
description: "Public class TSWRenderTarget3D in ThreeObjC."
---

```swift title="Declaration"
public class TSWRenderTarget3D: NSObject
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

### isRenderTarget3D

```swift title="Declaration"
@objc public var isRenderTarget3D: Bool
```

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

### scissor

```swift title="Declaration"
@objc public var scissor: TSWVector4
```

### viewport

```swift title="Declaration"
@objc public var viewport: TSWVector4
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

### multiview

```swift title="Declaration"
@objc public var multiview: Bool
```

### texture

```swift title="Declaration"
@objc public var texture: TSWRenderTargetTexture
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWRenderTargetTexture?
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
@objc public func clone() -> TSWRenderTarget3D
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWRenderTarget3D) -> TSWRenderTarget3D
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

