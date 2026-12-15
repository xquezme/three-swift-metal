---
title: "TSWMetalDeviceCapabilities"
sidebar_label: "TSWMetalDeviceCapabilities"
description: "Public class TSWMetalDeviceCapabilities in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalDeviceCapabilities: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(renderer: TSWRenderer)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### hasUnifiedMemory

```swift title="Declaration"
@objc public var hasUnifiedMemory: Bool
```

### recommendedMaxWorkingSetSize

```swift title="Declaration"
@objc public var recommendedMaxWorkingSetSize: UInt64
```

### maxBufferLength

```swift title="Declaration"
@objc public var maxBufferLength: Int
```

### maxThreadsPerThreadgroup

```swift title="Declaration"
@objc public var maxThreadsPerThreadgroup: TSWMetalDeviceCapabilitiesThreadgroupSize
```

### argumentBuffersTier

```swift title="Declaration"
@objc public var argumentBuffersTier: Int
```

### readWriteTextureTier

```swift title="Declaration"
@objc public var readWriteTextureTier: Int
```

### supportedSampleCounts

```swift title="Declaration"
@objc public var supportedSampleCounts: [Int]
```

### supportsApple7

```swift title="Declaration"
@objc public var supportsApple7: Bool
```

### supportsApple8

```swift title="Declaration"
@objc public var supportsApple8: Bool
```

### supportsApple9

```swift title="Declaration"
@objc public var supportsApple9: Bool
```

### supportsMac2

```swift title="Declaration"
@objc public var supportsMac2: Bool
```

### supportsRaytracing

```swift title="Declaration"
@objc public var supportsRaytracing: Bool
```

### supportsRaytracingFromRender

```swift title="Declaration"
@objc public var supportsRaytracingFromRender: Bool
```

### supportsFunctionPointers

```swift title="Declaration"
@objc public var supportsFunctionPointers: Bool
```

### supportsFunctionPointersFromRender

```swift title="Declaration"
@objc public var supportsFunctionPointersFromRender: Bool
```

### supportsDynamicLibraries

```swift title="Declaration"
@objc public var supportsDynamicLibraries: Bool
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWMetalDeviceCapabilities) -> Bool
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

