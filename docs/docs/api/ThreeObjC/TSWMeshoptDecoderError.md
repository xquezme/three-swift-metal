---
title: "TSWMeshoptDecoderError"
sidebar_label: "TSWMeshoptDecoderError"
description: "Public class TSWMeshoptDecoderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMeshoptDecoderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### decoderUnavailableCode

```swift title="Declaration"
@objc public static let decoderUnavailableCode = 0
```

### unsupportedModeCode

```swift title="Declaration"
@objc public static let unsupportedModeCode = 1
```

### malformedDataCode

```swift title="Declaration"
@objc public static let malformedDataCode = 2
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

