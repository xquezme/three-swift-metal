---
title: "TSWKTX2LoaderError"
sidebar_label: "TSWKTX2LoaderError"
description: "Public class TSWKTX2LoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWKTX2LoaderError: NSObject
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

### unsupportedSupercompressionCode

```swift title="Declaration"
@objc public static let unsupportedSupercompressionCode = 1
```

### basisTranscodingUnavailableCode

```swift title="Declaration"
@objc public static let basisTranscodingUnavailableCode = 2
```

### unsupportedFormatCode

```swift title="Declaration"
@objc public static let unsupportedFormatCode = 3
```

### unsupportedLayoutCode

```swift title="Declaration"
@objc public static let unsupportedLayoutCode = 4
```

### noTextureLoadedCode

```swift title="Declaration"
@objc public static let noTextureLoadedCode = 5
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

