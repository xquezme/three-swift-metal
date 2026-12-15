---
title: "TSWXRControllerProfileResolver"
sidebar_label: "TSWXRControllerProfileResolver"
description: "Public class TSWXRControllerProfileResolver in ThreeObjC."
---

```swift title="Declaration"
public final class TSWXRControllerProfileResolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    handler: @escaping (TSWWebXRInputSource, String, @escaping (String?, String?, NSError?) -> Void) -> Void
)
```

## Methods

### resolve

```swift title="Declaration"
public func resolve(
    _ source: TSWWebXRInputSource,
    path: String,
    completion: @escaping (String?, String?, NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

