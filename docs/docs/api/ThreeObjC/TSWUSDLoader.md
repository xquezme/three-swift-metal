---
title: "TSWUSDLoader"
sidebar_label: "TSWUSDLoader"
description: "Public class TSWUSDLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWUSDLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:path:error:) public func parseData(_ data: Data, path: String) throws -> TSWGroup
```

### parseText

```swift title="Declaration"
@objc(parseText:path:error:) public func parseText(_ text: String, path: String) throws -> TSWGroup
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

