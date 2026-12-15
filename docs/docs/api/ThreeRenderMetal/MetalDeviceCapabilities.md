---
title: "MetalDeviceCapabilities"
sidebar_label: "MetalDeviceCapabilities"
description: "A snapshot of the capabilities exposed by the renderer's Metal device."
---

```swift title="Declaration"
public struct MetalDeviceCapabilities: Sendable, Equatable
```

A snapshot of the capabilities exposed by the renderer's Metal device.

The values are gathered once from the active `MTLDevice` and can be used to choose
optional rendering paths such as multisampling, argument buffers, or GPU frame capture.

## Nested Types

### MetalThreadgroupSize

```swift title="Declaration"
public struct MetalThreadgroupSize: Sendable, Equatable
```

Threadgroup dimensions represented as plain integers.

#### Properties

##### width

```swift title="Declaration"
public let width: Int
```

The maximum threadgroup width.

##### height

```swift title="Declaration"
public let height: Int
```

The maximum threadgroup height.

##### depth

```swift title="Declaration"
public let depth: Int
```

The maximum threadgroup depth.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The marketing name of the Metal device.

### hasUnifiedMemory

```swift title="Declaration"
public let hasUnifiedMemory: Bool
```

Whether the device uses unified memory shared with the CPU.

### recommendedMaxWorkingSetSize

```swift title="Declaration"
public let recommendedMaxWorkingSetSize: UInt64
```

The recommended maximum working set size in bytes.

### maxBufferLength

```swift title="Declaration"
public let maxBufferLength: Int
```

The largest buffer length, in bytes, that the device can allocate.

### maxThreadsPerThreadgroup

```swift title="Declaration"
public let maxThreadsPerThreadgroup: MetalThreadgroupSize
```

The maximum threads per threadgroup along each axis.

### argumentBuffersTier

```swift title="Declaration"
public let argumentBuffersTier: Int
```

The highest argument buffers tier supported by the device.

### readWriteTextureTier

```swift title="Declaration"
public let readWriteTextureTier: Int
```

The highest read-write texture tier supported by the device.

### supportedSampleCounts

```swift title="Declaration"
public let supportedSampleCounts: [Int]
```

The multisample sample counts supported by the device.

### supportsApple7

```swift title="Declaration"
public let supportsApple7: Bool
```

Whether the device supports Apple GPU family 7 features.

### supportsApple8

```swift title="Declaration"
public let supportsApple8: Bool
```

Whether the device supports Apple GPU family 8 features.

### supportsApple9

```swift title="Declaration"
public let supportsApple9: Bool
```

Whether the device supports Apple GPU family 9 features.

### supportsMac2

```swift title="Declaration"
public let supportsMac2: Bool
```

Whether the device supports Mac family 2 features.

### supportsRaytracing

```swift title="Declaration"
public let supportsRaytracing: Bool
```

Whether the device supports hardware ray tracing.

### supportsRaytracingFromRender

```swift title="Declaration"
public let supportsRaytracingFromRender: Bool
```

Whether the device supports ray tracing or intersection work from render encoders.

### supportsFunctionPointers

```swift title="Declaration"
public let supportsFunctionPointers: Bool
```

Whether the device supports function pointers.

### supportsFunctionPointersFromRender

```swift title="Declaration"
public let supportsFunctionPointersFromRender: Bool
```

Whether the device supports function pointers from render encoders.

### supportsDynamicLibraries

```swift title="Declaration"
public let supportsDynamicLibraries: Bool
```

Whether the device supports dynamic shader libraries.

Defined in `Sources/ThreeRenderMetal/Resources/MetalDeviceCapabilities.swift` and module `ThreeRenderMetal`.

