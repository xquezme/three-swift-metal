---
title: "TSWJXLLoader"
sidebar_label: "TSWJXLLoader"
description: "Public class TSWJXLLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWJXLLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### parseData

```swift title="Declaration"
@objc public func parseData(_ data: Data) throws -> TSWDataTexture
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWDataTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWJXLLoader.swift` and module `ThreeObjC`.

