---
title: "TSWMetalRenderError"
sidebar_label: "TSWMetalRenderError"
description: "Public class TSWMetalRenderError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalRenderError: NSObject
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
@objc public static func noDevice() -> TSWMetalRenderError
```

### shaderCompilation

```swift title="Declaration"
public static func shaderCompilation(message: String) -> TSWMetalRenderError
```

### textureCreation

```swift title="Declaration"
@objc public static func textureCreation() -> TSWMetalRenderError
```

### bufferCreation

```swift title="Declaration"
@objc public static func bufferCreation() -> TSWMetalRenderError
```

### pipelineCreation

```swift title="Declaration"
public static func pipelineCreation(message: String) -> TSWMetalRenderError
```

### commandBuffer

```swift title="Declaration"
@objc public static func commandBuffer() -> TSWMetalRenderError
```

### renderPass

```swift title="Declaration"
@objc public static func renderPass() -> TSWMetalRenderError
```

### readbackFailed

```swift title="Declaration"
@objc public static func readbackFailed() -> TSWMetalRenderError
```

### invalidRenderTarget

```swift title="Declaration"
public static func invalidRenderTarget(message: String) -> TSWMetalRenderError
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

