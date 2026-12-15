---
title: "TSWThreeMFLoader"
sidebar_label: "TSWThreeMFLoader"
description: "Public class TSWThreeMFLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWThreeMFLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

