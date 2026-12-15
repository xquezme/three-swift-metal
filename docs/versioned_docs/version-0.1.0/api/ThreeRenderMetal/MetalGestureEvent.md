---
title: "MetalGestureEvent"
sidebar_label: "MetalGestureEvent"
description: "A continuous gesture event delivered by a platform view."
---

```swift title="Declaration"
public struct MetalGestureEvent: Sendable, Equatable
```

A continuous gesture event delivered by a platform view.

## Initializers

### init

```swift title="Declaration"
public init(
    kind: MetalGestureKind,
    value: Double,
    location: MetalPoint,
    pixelLocation: MetalPoint,
    isActive: Bool,
    timestamp: TimeInterval = 0
)
```

Creates a gesture event.

## Properties

### kind

```swift title="Declaration"
public let kind: MetalGestureKind
```

The gesture kind.

### value

```swift title="Declaration"
public let value: Double
```

The cumulative scale or rotation value.

### location

```swift title="Declaration"
public let location: MetalPoint
```

The gesture center in logical view coordinates.

### pixelLocation

```swift title="Declaration"
public let pixelLocation: MetalPoint
```

The gesture center in drawable pixel coordinates.

### isActive

```swift title="Declaration"
public let isActive: Bool
```

Whether the gesture is still active.

### timestamp

```swift title="Declaration"
public let timestamp: TimeInterval
```

The event timestamp in seconds.

Defined in `Sources/ThreeRenderMetal/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

