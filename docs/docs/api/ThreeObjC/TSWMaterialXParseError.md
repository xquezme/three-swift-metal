---
title: "TSWMaterialXParseError"
sidebar_label: "TSWMaterialXParseError"
description: "Public class TSWMaterialXParseError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXParseError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(code: Int, message: String)
```

## Properties

### invalidUTF8Code

```swift title="Declaration"
@objc public static let invalidUTF8Code = 0
```

### invalidXMLCode

```swift title="Declaration"
@objc public static let invalidXMLCode = 1
```

### code

```swift title="Declaration"
@objc public let code: Int
```

### message

```swift title="Declaration"
@objc public let message: String
```

### detail

```swift title="Declaration"
@objc public var detail: String?
```

### errorDescription

```swift title="Declaration"
@objc public var errorDescription: String?
```

### nsError

```swift title="Declaration"
@objc public var nsError: NSError
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

