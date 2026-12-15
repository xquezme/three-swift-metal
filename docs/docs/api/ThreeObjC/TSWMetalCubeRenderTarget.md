---
title: "TSWMetalCubeRenderTarget"
sidebar_label: "TSWMetalCubeRenderTarget"
description: "Public class TSWMetalCubeRenderTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalCubeRenderTarget: NSObject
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

### pixelFormat

```swift title="Declaration"
@objc public var pixelFormat: MTLPixelFormat
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### mipLevelCount

```swift title="Declaration"
@objc public var mipLevelCount: Int
```

### isDisposed

```swift title="Declaration"
@objc public var isDisposed: Bool
```

## Methods

### readFaceRGBA

```swift title="Declaration"
public func readFaceRGBA(face: Int) throws -> [CGFloat]
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

