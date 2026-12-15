---
title: "TSWTDSLoader"
sidebar_label: "TSWTDSLoader"
description: "Public class TSWTDSLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTDSLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### debug

```swift title="Declaration"
@objc public var debug: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:path:error:) public func parseData(_ data: Data, path: String) throws -> TSWGroup
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

