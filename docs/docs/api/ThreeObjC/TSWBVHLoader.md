---
title: "TSWBVHLoader"
sidebar_label: "TSWBVHLoader"
description: "Public class TSWBVHLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBVHLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### animateBonePositions

```swift title="Declaration"
@objc public var animateBonePositions: Bool
```

### animateBoneRotations

```swift title="Declaration"
@objc public var animateBoneRotations: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWBVHLoaderResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:) public func parseText(_ text: String) -> TSWBVHLoaderResult
```

### parseData

```swift title="Declaration"
@objc(parseData:) public func parseData(_ data: Data) -> TSWBVHLoaderResult?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

