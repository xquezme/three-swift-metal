---
title: "TSWImageLoader"
sidebar_label: "TSWImageLoader"
description: "Public class TSWImageLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWImageLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWImageSource) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

