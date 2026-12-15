---
title: "MetalRayTracingHit"
sidebar_label: "MetalRayTracingHit"
description: "The intersection of a ray with the acceleration structure."
---

```swift title="Declaration"
public struct MetalRayTracingHit: Sendable, Equatable
```

The intersection of a ray with the acceleration structure.

## Initializers

### init

```swift title="Declaration"
public init(
    distance: Float,
    barycentricCoordinates: Vector2,
    primitiveIndex: Int,
    instanceIndex: Int,
    geometryIndex: Int
)
```

Creates a hit result.

## Properties

### distance

```swift title="Declaration"
public let distance: Float
```

The distance along the ray direction.

### barycentricCoordinates

```swift title="Declaration"
public let barycentricCoordinates: Vector2
```

The triangle barycentric coordinates at the hit point.

### primitiveIndex

```swift title="Declaration"
public let primitiveIndex: Int
```

The primitive (triangle) index inside the hit geometry.

### instanceIndex

```swift title="Declaration"
public let instanceIndex: Int
```

The top-level instance index that was hit.

### geometryIndex

```swift title="Declaration"
public let geometryIndex: Int
```

The geometry index inside that instance.

Defined in `Sources/ThreeRenderMetal/MetalRayTracing.swift` and module `ThreeRenderMetal`.

