---
title: "TSWHDRCubeTextureLoader"
sidebar_label: "TSWHDRCubeTextureLoader"
description: "Public class TSWHDRCubeTextureLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWHDRCubeTextureLoader: NSObject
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

### hdrLoader

```swift title="Declaration"
@objc public var hdrLoader: TSWHDRLoader
```

## Methods

### setDataType

```swift title="Declaration"
@objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWHDRCubeTextureLoader
```

### loadURLs

```swift title="Declaration"
public func loadURLs(
    _ urls: [String],
    onLoad: @escaping (TSWTexture) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

