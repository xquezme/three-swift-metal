---
title: "TSWRenderTarget"
sidebar_label: "TSWRenderTarget"
description: "Public class TSWRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRenderTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithWidth:height:depth:) public init(width: Int, height: Int, depth: Int)
```

## Properties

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
@objc(setSizeWidth:height:) public func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Core/TSWCoreBufferAndRaycastFacades.swift` and module `ThreeObjC`.

