---
title: "TSWDRACOLoaderError"
sidebar_label: "TSWDRACOLoaderError"
description: "Public class TSWDRACOLoaderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWDRACOLoaderError: NSObject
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

### invalidDataCode

```swift title="Declaration"
@objc public static let invalidDataCode = 1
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

