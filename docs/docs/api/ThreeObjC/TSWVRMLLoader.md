---
title: "TSWVRMLLoader"
sidebar_label: "TSWVRMLLoader"
description: "Public class TSWVRMLLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVRMLLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWVRMLLoader.swift` and module `ThreeObjC`.

