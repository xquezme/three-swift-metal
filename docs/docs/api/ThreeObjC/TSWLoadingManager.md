---
title: "TSWLoadingManager"
sidebar_label: "TSWLoadingManager"
description: "Public class TSWLoadingManager in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLoadingManager: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### onStart

```swift title="Declaration"
@objc public var onStart: ((String, Int, Int) -> Void)?
```

### onLoad

```swift title="Declaration"
@objc public var onLoad: (() -> Void)?
```

### onProgress

```swift title="Declaration"
@objc public var onProgress: ((String, Int, Int) -> Void)?
```

### onError

```swift title="Declaration"
@objc public var onError: ((String) -> Void)?
```

## Methods

### itemStart

```swift title="Declaration"
@objc(itemStart:) public func itemStart(_ url: String)
```

### itemEnd

```swift title="Declaration"
@objc(itemEnd:) public func itemEnd(_ url: String)
```

### itemError

```swift title="Declaration"
@objc(itemError:) public func itemError(_ url: String)
```

### resolveURL

```swift title="Declaration"
@objc(resolveURL:) public func resolveURL(_ url: String) -> String
```

### setURLModifier

```swift title="Declaration"
@objc(setURLModifier:) @discardableResult public func setURLModifier(
    _ transform: @escaping (String) -> String
) -> TSWLoadingManager
```

### abortRequest

```swift title="Declaration"
@objc(abortRequest) public func abortRequest()
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

