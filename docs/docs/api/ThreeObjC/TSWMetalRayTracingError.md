---
title: "TSWMetalRayTracingError"
sidebar_label: "TSWMetalRayTracingError"
description: "Public class TSWMetalRayTracingError in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalRayTracingError: NSObject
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

### unsupportedDevice

```swift title="Declaration"
@objc public static func unsupportedDevice() -> TSWMetalRayTracingError
```

### noCommandQueue

```swift title="Declaration"
@objc public static func noCommandQueue() -> TSWMetalRayTracingError
```

### emptyGeometry

```swift title="Declaration"
@objc public static func emptyGeometry() -> TSWMetalRayTracingError
```

### emptyScene

```swift title="Declaration"
@objc public static func emptyScene() -> TSWMetalRayTracingError
```

### accelerationStructureCreation

```swift title="Declaration"
@objc public static func accelerationStructureCreation() -> TSWMetalRayTracingError
```

### commandBuffer

```swift title="Declaration"
@objc public static func commandBuffer() -> TSWMetalRayTracingError
```

### notBuilt

```swift title="Declaration"
@objc public static func notBuilt() -> TSWMetalRayTracingError
```

### shaderCompilation

```swift title="Declaration"
public static func shaderCompilation(message: String) -> TSWMetalRayTracingError
```

### pipelineCreation

```swift title="Declaration"
@objc public static func pipelineCreation() -> TSWMetalRayTracingError
```

### invalidRay

```swift title="Declaration"
@objc public static func invalidRay() -> TSWMetalRayTracingError
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

