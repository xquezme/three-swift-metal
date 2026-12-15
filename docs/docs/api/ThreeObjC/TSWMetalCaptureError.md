---
title: "TSWMetalCaptureError"
sidebar_label: "TSWMetalCaptureError"
description: "Public class TSWMetalCaptureError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalCaptureError: NSObject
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

### alreadyCapturing

```swift title="Declaration"
@objc public static func alreadyCapturing() -> TSWMetalCaptureError
```

### unsupportedDestination

```swift title="Declaration"
@objc public static func unsupportedDestination() -> TSWMetalCaptureError
```

### unavailable

```swift title="Declaration"
@objc public static func unavailable() -> TSWMetalCaptureError
```

### startFailed

```swift title="Declaration"
public static func startFailed(message: String) -> TSWMetalCaptureError
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

