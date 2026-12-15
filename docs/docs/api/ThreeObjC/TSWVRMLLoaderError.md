---
title: "TSWVRMLLoaderError"
sidebar_label: "TSWVRMLLoaderError"
description: "Public class TSWVRMLLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVRMLLoaderError: NSObject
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

### invalidDataCode

```swift title="Declaration"
@objc public static let invalidDataCode = 1
```

### unsupportedFeatureCode

```swift title="Declaration"
@objc public static let unsupportedFeatureCode = 2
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

