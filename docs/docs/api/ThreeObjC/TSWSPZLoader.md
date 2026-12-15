---
title: "TSWSPZLoader"
sidebar_label: "TSWSPZLoader"
description: "Public class TSWSPZLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSPZLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGeometry
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGeometry) -> Void, onError: @escaping (NSError) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWSPZLoader.swift` and module `ThreeObjC`.

