---
title: "TSWEXRExportError"
sidebar_label: "TSWEXRExportError"
description: "Public class TSWEXRExportError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEXRExportError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(code: Int, message: String)
```

## Properties

### unsupportedInputCode

```swift title="Declaration"
@objc public static let unsupportedInputCode: Int = 0
```

### unsupportedTextureTypeCode

```swift title="Declaration"
@objc public static let unsupportedTextureTypeCode: Int = 1
```

### unsupportedTextureFormatCode

```swift title="Declaration"
@objc public static let unsupportedTextureFormatCode: Int = 2
```

### invalidImageDataCode

```swift title="Declaration"
@objc public static let invalidImageDataCode: Int = 3
```

### dataTypeMismatchCode

```swift title="Declaration"
@objc public static let dataTypeMismatchCode: Int = 4
```

### invalidDimensionsCode

```swift title="Declaration"
@objc public static let invalidDimensionsCode: Int = 5
```

### unsupportedOutputTypeCode

```swift title="Declaration"
@objc public static let unsupportedOutputTypeCode: Int = 6
```

### unsupportedCompressionCode

```swift title="Declaration"
@objc public static let unsupportedCompressionCode: Int = 7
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

Defined in `Sources/ThreeObjC/Audio/TSWExportAudioFacades.swift` and module `ThreeObjC`.

