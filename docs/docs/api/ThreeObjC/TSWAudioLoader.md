---
title: "TSWAudioLoader"
sidebar_label: "TSWAudioLoader"
description: "Public class TSWAudioLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAudioLoader: NSObject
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
    onLoad: @escaping (AVAudioPCMBuffer) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

