---
title: "TSWUltraHDRLoader"
sidebar_label: "TSWUltraHDRLoader"
description: "Public class TSWUltraHDRLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUltraHDRLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: Int
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTexture
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWDataTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWUltraHDRLoader.swift` and module `ThreeObjC`.

