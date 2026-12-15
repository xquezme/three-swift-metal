---
title: "TSWHDRLoader"
sidebar_label: "TSWHDRLoader"
description: "Public class TSWHDRLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWHDRLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: Int
```

## Methods

### setDataType

```swift title="Declaration"
@objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWHDRLoader
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTextureTexData
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWDataTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

