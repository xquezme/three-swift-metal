---
title: "TSWLWOLoader"
sidebar_label: "TSWLWOLoader"
description: "Public class TSWLWOLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLWOLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### setPath

```swift title="Declaration"
@objc(setPath:) public func setPath(_ path: String) -> TSWLWOLoader
```

### setResourcePath

```swift title="Declaration"
@objc(setResourcePath:) public func setResourcePath(_ path: String) -> TSWLWOLoader
```

### parse

```swift title="Declaration"
@objc(parseData:path:modelName:) public func parse(
    _ data: Data,
    path: String,
    modelName: String,
) -> TSWLWOLoadResult
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWLWOLoadResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLWOLoader.swift` and module `ThreeObjC`.

