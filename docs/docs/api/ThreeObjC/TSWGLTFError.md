---
title: "TSWGLTFError"
sidebar_label: "TSWGLTFError"
description: "Public class TSWGLTFError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGLTFError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### invalidContainerCode

```swift title="Declaration"
@objc public static let invalidContainerCode = 0
```

### unsupportedVersionCode

```swift title="Declaration"
@objc public static let unsupportedVersionCode = 1
```

### malformedJSONCode

```swift title="Declaration"
@objc public static let malformedJSONCode = 2
```

### missingResourceCode

```swift title="Declaration"
@objc public static let missingResourceCode = 3
```

### invalidDataCode

```swift title="Declaration"
@objc public static let invalidDataCode = 4
```

### unsupportedExtensionCode

```swift title="Declaration"
@objc public static let unsupportedExtensionCode = 5
```

### unsupportedFeatureCode

```swift title="Declaration"
@objc public static let unsupportedFeatureCode = 6
```

### imageDecodingFailedCode

```swift title="Declaration"
@objc public static let imageDecodingFailedCode = 7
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

