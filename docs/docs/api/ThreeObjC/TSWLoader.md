---
title: "TSWLoader"
sidebar_label: "TSWLoader"
description: "Public class TSWLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(manager: TSWLoadingManager?)
```

## Properties

### defaultMaterialName

```swift title="Declaration"
@objc public static var defaultMaterialName: String
```

### manager

```swift title="Declaration"
@objc public var manager: TSWLoadingManager
```

### crossOrigin

```swift title="Declaration"
@objc public var crossOrigin: String
```

### withCredentials

```swift title="Declaration"
@objc public var withCredentials: Bool
```

### path

```swift title="Declaration"
@objc public var path: String
```

### resourcePath

```swift title="Declaration"
@objc public var resourcePath: String
```

### requestHeader

```swift title="Declaration"
@objc public var requestHeader: [String: String]
```

### priority

```swift title="Declaration"
@objc public var priority: String
```

### cache

```swift title="Declaration"
@objc public var cache: String
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: ((AnyObject) -> Void)?,
    onProgress: ((TSWLoaderProgress) -> Void)?,
    onError: ((NSError) -> Void)?,
)
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    onProgress: ((TSWLoaderProgress) -> Void)?,
    completion: @escaping (AnyObject?, NSError?) -> Void,
)
```

### parse

```swift title="Declaration"
public func parse(_ data: Any) -> Any?
```

### setCrossOrigin

```swift title="Declaration"
public func setCrossOrigin(_ crossOrigin: String) -> TSWLoader
```

### setWithCredentials

```swift title="Declaration"
public func setWithCredentials(_ newValue: Bool) -> TSWLoader
```

### setPath

```swift title="Declaration"
public func setPath(_ path: String) -> TSWLoader
```

### setResourcePath

```swift title="Declaration"
public func setResourcePath(_ resourcePath: String) -> TSWLoader
```

### setRequestHeader

```swift title="Declaration"
public func setRequestHeader(_ requestHeader: [String: String]) -> TSWLoader
```

### setPriority

```swift title="Declaration"
public func setPriority(_ priority: String) -> TSWLoader
```

### setCache

```swift title="Declaration"
public func setCache(_ cache: String) -> TSWLoader
```

### abort

```swift title="Declaration"
public func abort() -> TSWLoader
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

