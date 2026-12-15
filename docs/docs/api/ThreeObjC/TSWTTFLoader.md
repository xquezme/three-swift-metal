---
title: "TSWTTFLoader"
sidebar_label: "TSWTTFLoader"
description: "Public class TSWTTFLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTTFLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### reversed

```swift title="Declaration"
@objc public var reversed: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWTTFFontData) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWTTFFontData
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

