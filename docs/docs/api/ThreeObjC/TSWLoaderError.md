---
title: "TSWLoaderError"
sidebar_label: "TSWLoaderError"
description: "Public class TSWLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLoaderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithMessage:) public init(message: String)
```

### init (2)

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### code

```swift title="Declaration"
@objc public let code: Int
```

### message

```swift title="Declaration"
@objc public let message: String
```

### errorDescription

```swift title="Declaration"
@objc public var errorDescription: String?
```

### nsError

```swift title="Declaration"
@objc public var nsError: NSError
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

