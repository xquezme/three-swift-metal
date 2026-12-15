---
title: "MetalFrameMetrics"
sidebar_label: "MetalFrameMetrics"
description: "A snapshot of frame timing statistics collected by a render host."
---

```swift title="Declaration"
public struct MetalFrameMetrics: Sendable, Equatable
```

A snapshot of frame timing statistics collected by a render host.

## Properties

### frameCount

```swift title="Declaration"
public let frameCount: Int
```

The number of recorded frames.

### averageFrameTime

```swift title="Declaration"
public let averageFrameTime: TimeInterval
```

The average interval between frames in seconds, or zero when fewer than two frames exist.

### minimumFrameTime

```swift title="Declaration"
public let minimumFrameTime: TimeInterval
```

The shortest recorded frame interval in seconds.

### maximumFrameTime

```swift title="Declaration"
public let maximumFrameTime: TimeInterval
```

The longest recorded frame interval in seconds.

### framesPerSecond

```swift title="Declaration"
public var framesPerSecond: Double
```

The estimated frames per second from the average interval, or zero when unavailable.

Defined in `Sources/ThreeRenderMetal/Platform/MetalFrameMetrics.swift` and module `ThreeRenderMetal`.

