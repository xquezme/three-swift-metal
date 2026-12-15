---
title: "TSWJXLLoaderError"
sidebar_label: "TSWJXLLoaderError"
description: "Public class TSWJXLLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWJXLLoaderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### invalidImageDataCode

```swift title="Declaration"
@objc public static let invalidImageDataCode = 0
```

### unsupportedImageCode

```swift title="Declaration"
@objc public static let unsupportedImageCode = 1
```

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

