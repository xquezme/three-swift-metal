---
title: "TSWEXRLoader"
sidebar_label: "TSWEXRLoader"
description: "Public class TSWEXRLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEXRLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: Int
```

### outputFormat

```swift title="Declaration"
@objc public var outputFormat: Int
```

### part

```swift title="Declaration"
@objc public var part: Int
```

## Methods

### setDataType

```swift title="Declaration"
@objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWEXRLoader
```

### setOutputFormat

```swift title="Declaration"
@objc(setOutputFormatWithValue:) @discardableResult public func setOutputFormat(_ value: Int) -> TSWEXRLoader
```

### setPart

```swift title="Declaration"
@objc(setPartWithValue:) @discardableResult public func setPart(_ value: Int) -> TSWEXRLoader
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

