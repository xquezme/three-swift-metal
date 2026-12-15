---
title: "MetalRayTracingInstance"
sidebar_label: "MetalRayTracingInstance"
description: "An explicit bottom-level geometry and transform pair for acceleration structure builds."
---

```swift title="Declaration"
public struct MetalRayTracingInstance: Sendable
```

An explicit bottom-level geometry and transform pair for acceleration structure builds.

## Initializers

### init

```swift title="Declaration"
public init(
    geometryIndex: Int,
    transform: Matrix4 = Matrix4(),
    mask: UInt32 = 0xFF,
    opaque: Bool = true
)
```

Creates a ray tracing instance.

## Properties

### geometryIndex

```swift title="Declaration"
public var geometryIndex: Int
```

The zero-based index of the bottom-level geometry.

### transform

```swift title="Declaration"
public var transform: Matrix4
```

The world transform applied to the bottom-level geometry.

### mask

```swift title="Declaration"
public var mask: UInt32
```

The 8-bit instance mask tested by rays.

### opaque

```swift title="Declaration"
public var opaque: Bool
```

Whether the instance is treated as opaque geometry.

Defined in `Sources/ThreeRenderMetal/MetalRayTracing.swift` and module `ThreeRenderMetal`.

