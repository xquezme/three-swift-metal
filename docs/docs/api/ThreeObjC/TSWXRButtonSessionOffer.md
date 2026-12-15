---
title: "TSWXRButtonSessionOffer"
sidebar_label: "TSWXRButtonSessionOffer"
description: "Public class TSWXRButtonSessionOffer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWXRButtonSessionOffer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping (String, [String: Any], @escaping (AnyObject?, NSError?) -> Void) -> Void)
```

## Methods

### call

```swift title="Declaration"
public func call(mode: String, sessionInit: [String: Any], completion: @escaping (AnyObject?, NSError?) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

