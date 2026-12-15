---
title: "MetalRayTracingRay"
sidebar_label: "MetalRayTracingRay"
description: "A ray to trace against a MetalRayTracingScene."
---

```swift title="Declaration"
public struct MetalRayTracingRay: Sendable, Equatable
```

A ray to trace against a `MetalRayTracingScene`.

## Properties

### origin

```swift title="Declaration"
public var origin: Vector3
```

The ray origin in world space.

### direction

```swift title="Declaration"
public var direction: Vector3
```

The ray direction. It does not need to be normalized; distance is measured along it.

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat
```

The maximum distance along the ray to test.

Defined in `Sources/ThreeRenderMetal/RayTracing/MetalRayTracing.swift` and module `ThreeRenderMetal`.

