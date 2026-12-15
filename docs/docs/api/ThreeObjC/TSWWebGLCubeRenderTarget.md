---
title: "TSWWebGLCubeRenderTarget"
sidebar_label: "TSWWebGLCubeRenderTarget"
description: "Public class TSWWebGLCubeRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLCubeRenderTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(size: Int)
```

### init (3)

```swift title="Declaration"
public init(size: Int, options: TSWRenderTargetOptions?)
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

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### options

```swift title="Declaration"
@objc public var options: TSWRenderTargetOptions
```

## Methods

### fromEquirectangularTexture

```swift title="Declaration"
public func fromEquirectangularTexture(
    renderer: TSWRenderer,
    texture source: TSWTexture,
) throws -> TSWWebGLCubeRenderTarget
```

### clear

```swift title="Declaration"
public func clear(renderer: TSWRenderer, color: Bool, depth: Bool, stencil: Bool)
```

### clear (2)

```swift title="Declaration"
public func clear(renderer: TSWRenderer)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

