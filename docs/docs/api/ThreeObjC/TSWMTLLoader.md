---
title: "TSWMTLLoader"
sidebar_label: "TSWMTLLoader"
description: "Public class TSWMTLLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMTLLoader: NSObject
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
    onLoad: @escaping (TSWMaterialCreator) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:path:) public func parseText(_ text: String, path: String) -> TSWMaterialCreator
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

