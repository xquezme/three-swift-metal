---
title: "TSWNRRDLoader"
sidebar_label: "TSWNRRDLoader"
description: "Public class TSWNRRDLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNRRDLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### segmentation

```swift title="Declaration"
@objc public var segmentation: Bool
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWVolume
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWVolume) -> Void, onError: @escaping (NSError) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWNRRDLoader.swift` and module `ThreeObjC`.

