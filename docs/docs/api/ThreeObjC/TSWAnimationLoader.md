---
title: "TSWAnimationLoader"
sidebar_label: "TSWAnimationLoader"
description: "Public class TSWAnimationLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationLoader: NSObject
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
    onLoad: @escaping ([TSWAnimationClip]) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseJSON

```swift title="Declaration"
@objc(parseJSON:error:) public func parseJSON(_ json: [Any]) throws -> [TSWAnimationClip]
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

