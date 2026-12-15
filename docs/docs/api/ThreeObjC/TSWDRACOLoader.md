---
title: "TSWDRACOLoader"
sidebar_label: "TSWDRACOLoader"
description: "Public class TSWDRACOLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWDRACOLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:completion:) public func parseData(
    _ data: Data,
    completion: @escaping (TSWBufferGeometry?, NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

