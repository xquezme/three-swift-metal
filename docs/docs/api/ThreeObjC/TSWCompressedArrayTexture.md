---
title: "TSWCompressedArrayTexture"
sidebar_label: "TSWCompressedArrayTexture"
description: "Public class TSWCompressedArrayTexture in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCompressedArrayTexture: TSWTexture
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    mipmaps: [TSWTextureMipmap],
    width: Int,
    height: Int,
    depth: Int,
    format: Int,
    type: Int,
)
```

### init (3)

```swift title="Declaration"
public convenience init(width: Int, height: Int, depth: Int, format: Int, type: Int)
```

## Properties

### wrapR

```swift title="Declaration"
@objc public var wrapR: Int
```

### layerUpdates

```swift title="Declaration"
@objc public var layerUpdates: [Int]
```

## Methods

### addLayerUpdate

```swift title="Declaration"
public func addLayerUpdate(_ layerIndex: Int)
```

### clearLayerUpdates

```swift title="Declaration"
@objc public func clearLayerUpdates()
```

Defined in `Sources/ThreeObjC/Materials/TSWTextureControlsFacades.swift` and module `ThreeObjC`.

