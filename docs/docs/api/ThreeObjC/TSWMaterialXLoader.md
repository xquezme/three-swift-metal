---
title: "TSWMaterialXLoader"
sidebar_label: "TSWMaterialXLoader"
description: "Public class TSWMaterialXLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### dispose

```swift title="Declaration"
@objc public func dispose() -> TSWMaterialXLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWMaterialXParseResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### loadURL (2)

```swift title="Declaration"
public func loadURL(
    _ url: String,
    options: TSWMaterialXLoaderOptions,
    onLoad: @escaping (TSWMaterialXParseResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
public func parseText(_ text: String, options: TSWMaterialXLoaderOptions) throws -> TSWMaterialXParseResult
```

### parseBuffer

```swift title="Declaration"
public func parseBuffer(
    _ data: Data,
    url: String,
    options: TSWMaterialXLoaderOptions,
) throws -> TSWMaterialXParseResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

