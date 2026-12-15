---
title: "TSWImageBitmapLoader"
sidebar_label: "TSWImageBitmapLoader"
description: "Public class TSWImageBitmapLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWImageBitmapLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

## Properties

### options

```swift title="Declaration"
@objc public var options: TSWImageBitmapOptions
```

## Methods

### setOptions

```swift title="Declaration"
@objc(setOptionsWithValue:) @discardableResult public func setOptions(
    _ options: TSWImageBitmapOptions
) -> TSWImageBitmapLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWImageSource) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### abort

```swift title="Declaration"
@objc public func abort() -> TSWImageBitmapLoader
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

