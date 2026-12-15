---
title: "TSWFBXLoader"
sidebar_label: "TSWFBXLoader"
description: "Public class TSWFBXLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFBXLoader: NSObject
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
@objc(parseData:path:) public func parseData(_ data: Data, path: String) -> TSWGroup?
```

### parseText

```swift title="Declaration"
@objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWGroup?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

