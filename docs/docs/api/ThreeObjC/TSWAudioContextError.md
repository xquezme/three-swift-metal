---
title: "TSWAudioContextError"
sidebar_label: "TSWAudioContextError"
description: "Public class TSWAudioContextError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAudioContextError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(code: Int, message: String)
```

## Properties

### audioHardwareUnavailableCode

```swift title="Declaration"
@objc public static let audioHardwareUnavailableCode: Int = 0
```

### invalidAudioFormatCode

```swift title="Declaration"
@objc public static let invalidAudioFormatCode: Int = 1
```

### engineStartFailedCode

```swift title="Declaration"
@objc public static let engineStartFailedCode: Int = 2
```

### manualRenderingUnavailableCode

```swift title="Declaration"
@objc public static let manualRenderingUnavailableCode: Int = 3
```

### offlineRenderBufferTooLargeCode

```swift title="Declaration"
@objc public static let offlineRenderBufferTooLargeCode: Int = 4
```

### offlineRenderFailedCode

```swift title="Declaration"
@objc public static let offlineRenderFailedCode: Int = 5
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

