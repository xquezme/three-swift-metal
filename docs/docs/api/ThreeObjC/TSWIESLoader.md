---
title: "TSWIESLoader"
sidebar_label: "TSWIESLoader"
description: "Public class TSWIESLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWIESLoader: NSObject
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

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWDataTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:) public func parseText(_ text: String) -> TSWDataTexture
```

### parseData

```swift title="Declaration"
@objc(parseData:) public func parseData(_ data: Data) -> TSWDataTexture?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

