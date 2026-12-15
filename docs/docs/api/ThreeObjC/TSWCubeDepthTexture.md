---
title: "TSWCubeDepthTexture"
sidebar_label: "TSWCubeDepthTexture"
description: "Public class TSWCubeDepthTexture in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCubeDepthTexture: TSWTexture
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
public init(
    size: Int,
    type: Int,
    mapping: Int,
    wrapS: Int,
    wrapT: Int,
    magFilter: Int,
    minFilter: Int,
    anisotropy: Int,
    format: Int,
)
```

## Properties

### isCubeTexture

```swift title="Declaration"
@objc public var isCubeTexture: Bool
```

### images

```swift title="Declaration"
@objc public var images: [TSWImageSource]
```

Defined in `Sources/ThreeObjC/Materials/TSWTextureControlsFacades.swift` and module `ThreeObjC`.

