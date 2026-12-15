---
title: "TSWMetalBinaryArchiveError"
sidebar_label: "TSWMetalBinaryArchiveError"
description: "Public class TSWMetalBinaryArchiveError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalBinaryArchiveError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(code: Int, message: String?)
```

## Properties

### code

```swift title="Declaration"
@objc public var code: Int
```

### errorDescription

```swift title="Declaration"
@objc public var errorDescription: String
```

### localizedDescription

```swift title="Declaration"
@objc public var localizedDescription: String
```

### nsError

```swift title="Declaration"
@objc public var nsError: NSError
```

## Methods

### noDevice

```swift title="Declaration"
@objc public static func noDevice() -> TSWMetalBinaryArchiveError
```

### creationFailed

```swift title="Declaration"
@objc public static func creationFailed() -> TSWMetalBinaryArchiveError
```

### pipelineAdditionFailed

```swift title="Declaration"
public static func pipelineAdditionFailed(message: String) -> TSWMetalBinaryArchiveError
```

### serializationFailed

```swift title="Declaration"
public static func serializationFailed(message: String) -> TSWMetalBinaryArchiveError
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

