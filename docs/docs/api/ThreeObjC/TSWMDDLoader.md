---
title: "TSWMDDLoader"
sidebar_label: "TSWMDDLoader"
description: "Public class TSWMDDLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMDDLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWMDDLoaderResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWMDDLoaderResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

