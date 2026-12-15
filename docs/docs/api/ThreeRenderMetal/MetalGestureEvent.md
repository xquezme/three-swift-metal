---
title: "MetalGestureEvent"
sidebar_label: "MetalGestureEvent"
description: "A continuous gesture event delivered by a platform view."
---

```swift title="Declaration"
public struct MetalGestureEvent: Sendable, Equatable
```

A continuous gesture event delivered by a platform view.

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
public let location: CGPoint
```

The gesture center in logical view coordinates.

### pixelLocation

```swift title="Declaration"
public let pixelLocation: CGPoint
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

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

