---
title: "TSWUSDZExportError"
sidebar_label: "TSWUSDZExportError"
description: "Public class TSWUSDZExportError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUSDZExportError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(code: Int, message: String)
```

## Properties

### compressedTextureRequiresTextureUtilsCode

```swift title="Declaration"
@objc public static let compressedTextureRequiresTextureUtilsCode: Int = 0
```

### invalidDecompressedTextureCode

```swift title="Declaration"
@objc public static let invalidDecompressedTextureCode: Int = 1
```

### invalidImageDataCode

```swift title="Declaration"
@objc public static let invalidImageDataCode: Int = 2
```

### unsupportedTextureImageCode

```swift title="Declaration"
@objc public static let unsupportedTextureImageCode: Int = 3
```

### unsupportedTextureFormatCode

```swift title="Declaration"
@objc public static let unsupportedTextureFormatCode: Int = 4
```

### imageEncodingFailedCode

```swift title="Declaration"
@objc public static let imageEncodingFailedCode: Int = 5
```

### archiveTooLargeCode

```swift title="Declaration"
@objc public static let archiveTooLargeCode: Int = 6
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

