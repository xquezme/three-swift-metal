---
title: "TSWNodeError"
sidebar_label: "TSWNodeError"
description: "Public class TSWNodeError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(message: String, stackTrace: String?)
```

### init (2)

```swift title="Declaration"
public convenience init(message: String)
```

## Properties

### message

```swift title="Declaration"
@objc public var message: String
```

### stackTrace

```swift title="Declaration"
@objc public var stackTrace: String?
```

### errorDescription

```swift title="Declaration"
@objc public var errorDescription: String?
```

### nsError

```swift title="Declaration"
@objc public var nsError: NSError
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

