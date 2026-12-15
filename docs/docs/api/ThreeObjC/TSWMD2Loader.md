---
title: "TSWMD2Loader"
sidebar_label: "TSWMD2Loader"
description: "Public class TSWMD2Loader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMD2Loader: NSObject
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
    onLoad: @escaping (TSWBufferGeometry) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWBufferGeometry
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

