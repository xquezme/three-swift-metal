---
title: "MetalRayTracingInstance"
sidebar_label: "MetalRayTracingInstance"
description: "An explicit bottom-level geometry and transform pair for acceleration structure builds."
---

```swift title="Declaration"
public struct MetalRayTracingInstance: Sendable
```

An explicit bottom-level geometry and transform pair for acceleration structure builds.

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

Defined in `Sources/ThreeRenderMetal/RayTracing/MetalRayTracing.swift` and module `ThreeRenderMetal`.

