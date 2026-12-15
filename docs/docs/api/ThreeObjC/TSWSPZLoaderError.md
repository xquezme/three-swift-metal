---
title: "TSWSPZLoaderError"
sidebar_label: "TSWSPZLoaderError"
description: "Public class TSWSPZLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSPZLoaderError: NSObject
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

### invalidMagicCode

```swift title="Declaration"
@objc public static let invalidMagicCode = 1
```

### unsupportedVersionCode

```swift title="Declaration"
@objc public static let unsupportedVersionCode = 2
```

### unsupportedSHDegreeCode

```swift title="Declaration"
@objc public static let unsupportedSHDegreeCode = 3
```

### invalidByteLengthCode

```swift title="Declaration"
@objc public static let invalidByteLengthCode = 4
```

### unsupportedCompressionCode

```swift title="Declaration"
@objc public static let unsupportedCompressionCode = 5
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

