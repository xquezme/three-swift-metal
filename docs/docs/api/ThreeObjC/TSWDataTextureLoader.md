---
title: "TSWDataTextureLoader"
sidebar_label: "TSWDataTextureLoader"
description: "Public class TSWDataTextureLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWDataTextureLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTextureTexData
```

### createDataTexture

```swift title="Declaration"
@objc(createDataTextureFromData:error:) public func createDataTexture(_ buffer: Data) throws -> TSWDataTexture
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

