---
title: "MetalScrollEvent"
sidebar_label: "MetalScrollEvent"
description: "A scroll wheel or trackpad scroll event."
---

```swift title="Declaration"
public struct MetalScrollEvent: Sendable, Equatable
```

A scroll wheel or trackpad scroll event.

## Properties

### location

```swift title="Declaration"
public let location: CGPoint
```

The location in logical view coordinates.

### pixelLocation

```swift title="Declaration"
public let pixelLocation: CGPoint
```

The location in drawable pixel coordinates.

### deltaX

```swift title="Declaration"
public let deltaX: Double
```

The horizontal scroll delta.

### deltaY

```swift title="Declaration"
public let deltaY: Double
```

The vertical scroll delta.

### isPrecise

```swift title="Declaration"
public let isPrecise: Bool
```

Whether the event originates from a precise trackpad.

### modifiers

```swift title="Declaration"
public let modifiers: MetalModifiers
```

The active modifier keys.

### timestamp

```swift title="Declaration"
public let timestamp: TimeInterval
```

The event timestamp in seconds.

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

