---
title: "TSWMaterialXArchiveError"
sidebar_label: "TSWMaterialXArchiveError"
description: "Public class TSWMaterialXArchiveError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXArchiveError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(code: Int, message: String)
```

## Properties

### invalidArchiveCode

```swift title="Declaration"
@objc public static let invalidArchiveCode = 0
```

### missingMtlxCode

```swift title="Declaration"
@objc public static let missingMtlxCode = 1
```

### multipleMtlxCode

```swift title="Declaration"
@objc public static let multipleMtlxCode = 2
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

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

