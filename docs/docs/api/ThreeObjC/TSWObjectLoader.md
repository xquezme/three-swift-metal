---
title: "TSWObjectLoader"
sidebar_label: "TSWObjectLoader"
description: "Public class TSWObjectLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWObjectLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWObject3D) -> Void, onError: @escaping (NSError) -> Void)
```

### parseJSON

```swift title="Declaration"
@objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWObject3D
```

### parseJSONAsync

```swift title="Declaration"
public func parseJSONAsync(_ json: [String: Any], completion: @escaping (TSWObject3D?, NSError?) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

