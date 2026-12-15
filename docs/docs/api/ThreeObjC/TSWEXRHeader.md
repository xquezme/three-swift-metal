---
title: "TSWEXRHeader"
sidebar_label: "TSWEXRHeader"
description: "Public class TSWEXRHeader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEXRHeader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    compression: String,
    dataWindow: TSWEXRHeaderBox,
    displayWindow: TSWEXRHeaderBox,
    channels: [TSWEXRHeaderChannel],
    lineOrder: String,
    pixelAspectRatio: CGFloat,
    version: Int,
    spec: Int,
)
```

## Properties

### compression

```swift title="Declaration"
@objc public var compression: String
```

### dataWindow

```swift title="Declaration"
@objc public var dataWindow: TSWEXRHeaderBox
```

### displayWindow

```swift title="Declaration"
@objc public var displayWindow: TSWEXRHeaderBox
```

### channels

```swift title="Declaration"
@objc public var channels: [TSWEXRHeaderChannel]
```

### lineOrder

```swift title="Declaration"
@objc public var lineOrder: String
```

### pixelAspectRatio

```swift title="Declaration"
@objc public var pixelAspectRatio: CGFloat
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### spec

```swift title="Declaration"
@objc public var spec: Int
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

