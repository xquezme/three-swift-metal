---
title: "TSWPDBLoader"
sidebar_label: "TSWPDBLoader"
description: "Public class TSWPDBLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPDBLoader: NSObject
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
    onLoad: @escaping (TSWPDBLoaderResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:) public func parseText(_ text: String) -> TSWPDBLoaderResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

