---
title: "TSWVTKLoaderError"
sidebar_label: "TSWVTKLoaderError"
description: "Public class TSWVTKLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVTKLoaderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### invalidHeaderCode

```swift title="Declaration"
@objc public static let invalidHeaderCode = 0
```

### missingFieldCode

```swift title="Declaration"
@objc public static let missingFieldCode = 1
```

### invalidDataCode

```swift title="Declaration"
@objc public static let invalidDataCode = 2
```

### unsupportedFormatCode

```swift title="Declaration"
@objc public static let unsupportedFormatCode = 3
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

