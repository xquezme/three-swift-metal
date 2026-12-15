---
title: "TSWGCodeLoader"
sidebar_label: "TSWGCodeLoader"
description: "Public class TSWGCodeLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGCodeLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### splitLayer

```swift title="Declaration"
@objc public var splitLayer: Bool
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

