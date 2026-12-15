---
title: "TSWFileLoader"
sidebar_label: "TSWFileLoader"
description: "Public class TSWFileLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFileLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

## Properties

### mimeType

```swift title="Declaration"
@objc public var mimeType: String
```

### responseType

```swift title="Declaration"
@objc public var responseType: String
```

## Methods

### setResponseType

```swift title="Declaration"
@objc(setResponseTypeWithValue:) @discardableResult public func setResponseType(_ value: String) -> TSWFileLoader
```

### setMimeType

```swift title="Declaration"
@objc(setMimeTypeWithValue:) @discardableResult public func setMimeType(_ value: String) -> TSWFileLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (AnyObject?) -> Void, onError: @escaping (NSError) -> Void)
```

### abort

```swift title="Declaration"
@objc public func abort() -> TSWFileLoader
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

