---
title: "TSWUltraHDRLoaderError"
sidebar_label: "TSWUltraHDRLoaderError"
description: "Public class TSWUltraHDRLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUltraHDRLoaderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### invalidImageCode

```swift title="Declaration"
@objc public static let invalidImageCode = 0
```

### unsupportedTypeCode

```swift title="Declaration"
@objc public static let unsupportedTypeCode = 1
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

