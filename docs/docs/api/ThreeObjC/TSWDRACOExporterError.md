---
title: "TSWDRACOExporterError"
sidebar_label: "TSWDRACOExporterError"
description: "Public class TSWDRACOExporterError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWDRACOExporterError: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCode:message:) public init(code: Int, message: String)
```

## Properties

### unsupportedObjectCode

```swift title="Declaration"
@objc public static let unsupportedObjectCode = 0
```

### encodingFailedCode

```swift title="Declaration"
@objc public static let encodingFailedCode = 1
```

### deprecatedParseCode

```swift title="Declaration"
@objc public static let deprecatedParseCode = 2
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

