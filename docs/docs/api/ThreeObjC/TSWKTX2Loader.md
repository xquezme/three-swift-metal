---
title: "TSWKTX2Loader"
sidebar_label: "TSWKTX2Loader"
description: "Public class TSWKTX2Loader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWKTX2Loader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:completion:) public func parseData(
    _ data: Data,
    completion: @escaping (TSWTexture?, NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

